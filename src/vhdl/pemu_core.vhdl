--core: parameterized engines on shared pins, synchronous host bus and time unit.
--
--pins 0-3 are ui[7:4] (in), 4-9 uo[7:2] (out), 10-17 uio[7:0] (both),
--18 the pps on ui[3] (in), 19 two pins xored or anded (spacewire / coinc).
--ui[2:0] and uo[0] are reserved for a wrapper's host bus, ui[3] the pps,
--host_irq (also uo[1]) is high while any engine has something in its rx fifo,
--in tmr mode an engine is named in the fault register, or a breakpoint hit.
--with fault_pin set, uo[6] is high only while an engine is named, in tmr mode.
--pin 4 leaves on uo[2] through the time unit's dtc, a delay of a fraction of
--a clock; pin 9 leaves on uo[7], or the 1-bit sigma-delta dac when enabled.
--
--host map, 16 bit words:
--  0x0000-0x00ff  program, bank b at 64 * b
--  0x8000 id, 0x8001 scratch, 0x8002 rev (0x0340), 0x8003 cap
--  0x8004 spi_cfg: 0 crc_en, 1 crc_err (w1c), 15:8 crc_cnt
--  0x8005 wdt_load (r: wdt_cnt), 0x8006 wdt_ctrl: 0 en, 1 mode, 2 auto,
--         5:4 presc, 8 fired (w1c), 9 safe, 15 kick
--  0x8007 wr_cnt: host words written, 7:0, wraps, read only
--  0x8008 ring_cnt: the ring's edges either way in the last 16384 clocks,
--         13:0, read only
--  0x8009 cap2: v3.4 feature bits, read only
--  0x8020-0x802f time unit, see tdc.vhdl
--  0x8010/11 pin out, 0x8012/13 pin dirs, 0x8014/15 open drain, lo/hi
--  0x8016 engine enables, one bit each, so engines start on one clock
--  0x8017 pin 19 is pin 4:0 xor (bit 15=0) or and (bit 15=1) pin 12:8
--  0x8018 tmr: 0 tmr mode, 1 fault_pin (uo[6] shows the fault),
--         13:12 fault_inj (write only: 1/2/3 flips copy 0/1/2 pin 4 while
--         tmr stays on and no fault is active).
--         reads 6:4 the engines named off the vote, 8 the write lock open
--  0x8019 resync: all three restart on one clock at pc 13:8, fifos
--         emptied, fault cleared, 0 runs them
--  0x801a seu count, engines newly named off the vote, saturating
--  0x801b write lock: 0xa5 then 0x5a, on consecutive writes, opens it
--         for program and configuration writes until an engine runs
--  0x801c dac_val: 16 bit sigma-delta vcxo dac target
--  0x801d dac_ctrl: 0 dac_en (drives uo[7]), 1 dac_auto (latches e0 y_lo on irq 7)
--  0x801e dbg_step: write bit k to step stopped engine k 1 clock; reads bp_hit
--  0x801f trim: 3:0 ch2 vernier phase trim (reset 1), 7:4 uo[3] skew trim (reset 0)
--  0x8100 + 0x20 * e, engine e (all three at once in tmr mode, reads
--  from e):
--    +0 ctrl: 0 enable, 1 restart, 13:8 start pc (reads 15:10 pc)
--    +1 in_base 4:0, out_base 9:5, out_count 15:10
--    +2 set_base 4:0, set_count 7:5, side_base 12:8, side_n 14:13
--    +3 side_opt 0, in_right 1, out_right 2, pair 3, jmp_pin 8:4,
--       fjoin_tx 9, fjoin_rx 10
--    +4 wrap_bottom 5:0, wrap_top 13:8
--    +5 push_thresh 5:0, pull_thresh 13:8
--    +6/7 nco increment lo/hi
--    +8/9 tx lo/hi, writing hi pushes
--    +10/11 rx lo/hi, reading lo holds hi and pops once the host clocks
--        its first bit
--    +12 status: tx level 2:0, rx level 6:4, f 8, pc 15:10
--    +13/14 crc polynomial lo/hi
--    +15 line code: msb first 0, on out 1, on in 2, nrzi 3, diff 4,
--        ones only 5, stuff after 8:6
--    +16 nco loop: p shift 3:0, i shift 7:4 (0 off), on 8
--    +17 breakpoint: 5:0 bp_pc, 8 bp_en, reads 9 bp_hit
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pemu_pkg.all;

entity pemu_core is
    generic (
        ENGINES_N  : natural := ENGINES;
        PROG_DEPTH : natural := PDEPTH;
        FIFO_DEPTH : natural := FIFO_N
    );
    port (
        clk      : in  std_logic;
        rst_n    : in  std_logic;
        ui_in    : in  std_logic_vector(7 downto 0);
        uo_out   : out std_logic_vector(7 downto 0);
        uio_in   : in  std_logic_vector(7 downto 0);
        uio_out  : out std_logic_vector(7 downto 0);
        uio_oe   : out std_logic_vector(7 downto 0);
        bus_addr : in  unsigned(15 downto 0);
        bus_wdat : in  std_logic_vector(15 downto 0);
        bus_we   : in  std_logic;
        bus_re   : in  std_logic;
        bus_take : in  std_logic;
        bus_rdat : out std_logic_vector(15 downto 0);
        host_irq : out std_logic;
        crc_en   : out std_logic;
        crc_bad  : in  std_logic := '0'
    );
end entity;

architecture rtl of pemu_core is
    signal addr          : unsigned(15 downto 0);
    signal wdat, rdat    : std_logic_vector(15 downto 0);
    signal we, re, take  : std_logic;
    signal reg_dat       : std_logic_vector(15 downto 0);
    signal scratch       : std_logic_vector(15 downto 0);

    signal prog_sel      : std_logic;
    signal pc_arr        : paddr_arr(0 to ENGINES_N - 1);
    signal instr_arr     : word_arr(0 to ENGINES_N - 1);
    signal ir_arr        : word_arr(0 to ENGINES_N - 1);
    signal prog_raddr    : paddr_arr(0 to ENGINES_N - 1);
    signal pair_v        : std_logic_vector(ENGINES_N - 1 downto 0);

    --the pins as the pads have them, the vote of the copies below
    signal pin_out, pin_dir, pin_od : u32;
    signal xa, xb        : unsigned(4 downto 0);
    signal x_and         : std_logic;
    signal pad, s1, s2, s3 : u32;
    signal rst_q         : std_logic_vector(1 downto 0);
    signal rst           : std_logic;
    signal tb            : unsigned(47 downto 0);
    signal tb24          : u32;
    signal irq           : std_logic_vector(7 downto 0);

    signal cfg           : cfg_arr(0 to ENGINES_N - 1);
    signal enable, restart : std_logic_vector(ENGINES_N - 1 downto 0);
    --a restart reaches the engines a clock after its write, with the start
    --pc that write set
    signal rst_eng       : std_logic_vector(ENGINES_N - 1 downto 0);
    signal flush, rs_w   : std_logic;
    type pc6_arr is array (natural range <>) of unsigned(5 downto 0);
    signal start_pc      : pc6_arr(0 to ENGINES_N - 1);
    signal om, ov, dm, dv : u32_arr(0 to ENGINES_N - 1);
    --each engine's pins and enable a clock late, so the wire across the die
    --to the shared pin register gets a clock of its own
    signal omq, ovq, dmq, dvq : u32_arr(0 to ENGINES_N - 1);
    signal en_q          : std_logic_vector(ENGINES_N - 1 downto 0);
    --hardware debugger: per-engine pc breakpoint, pre-registered match
    signal bp_pc         : pc6_arr(0 to ENGINES_N - 1);
    signal bp_en, bp_hit : std_logic_vector(ENGINES_N - 1 downto 0);
    signal bp_eq, bp_match : std_logic_vector(ENGINES_N - 1 downto 0);
    signal eng_en        : std_logic_vector(ENGINES_N - 1 downto 0);
    --spi write crc-8 config/status and 8-bit host-kicked watchdog
    signal spi_crc_en, spi_crc_err : std_logic;
    signal spi_crc_cnt   : unsigned(7 downto 0);
    signal wr_cnt        : unsigned(7 downto 0);  --every write word the host port took
    signal wdt_load, wdt_cnt : unsigned(7 downto 0);
    signal wdt_en, wdt_mode, wdt_auto : std_logic;
    signal wdt_presc     : unsigned(1 downto 0);
    signal wdt_fired, wdt_safe : std_logic;
    signal wdt_tick, wdt_kick, wdt_exp, wdt_rs : std_logic;
    --vernier phase trim on ch2 and fine skew trim on uo[3]
    signal ch2_trim, uo3_trim : unsigned(3 downto 0);
    signal p4_in, uo3_in, uo3_q : std_logic;
    --16-bit sigma-delta vcxo dac on uo[7]
    type u16_arr is array (natural range <>) of unsigned(15 downto 0);
    signal y_lo          : u16_arr(0 to ENGINES_N - 1);
    signal dac_val, dac_acc : unsigned(15 downto 0);
    signal dac_en, dac_auto, dac_out : std_logic;
    --a host read of a bank, its address and bank piped to match u_eng.ir
    signal hr_addr       : paddr_t;
    signal hr_sel        : std_logic_vector(ENGINES_N - 1 downto 0);
    signal hr_bank, hr_bank2 : unsigned(1 downto 0);
    signal hr_rd, hr_rd2 : std_logic;
    type irq_arr is array (natural range <>) of std_logic_vector(7 downto 0);
    signal iset, iclr    : irq_arr(0 to ENGINES_N - 1);
    signal tx_push, rx_pop : std_logic_vector(ENGINES_N - 1 downto 0);
    signal tx_lo         : word_arr(0 to ENGINES_N - 1);
    signal tx_word       : u32;
    signal rx_data       : u32_arr(0 to ENGINES_N - 1);
    type lvl_arr is array (natural range <>) of unsigned(2 downto 0);
    signal tx_lvl, rx_lvl : lvl_arr(0 to ENGINES_N - 1);
    signal pc_dbg        : pc6_arr(0 to ENGINES_N - 1);
    signal f_dbg         : std_logic_vector(ENGINES_N - 1 downto 0);
    signal rx_hold       : word_arr(0 to ENGINES_N - 1);
    --a read of an engine register is taken next to each engine first and
    --picked a clock later, still a clock before the bus side takes it
    signal ew            : word_arr(0 to ENGINES_N - 1);
    signal ew_on         : std_logic_vector(ENGINES_N - 1 downto 0);

    signal t_hit, t_rise : std_logic_vector(NCH - 1 downto 0);
    signal t_stamp       : u32_arr(0 to NCH - 1);
    signal t_dat         : std_logic_vector(15 downto 0);
    signal t_sel, t_rd   : std_logic;
    signal ring_cnt      : unsigned(13 downto 0);
    --uo[2]'s dtc: the host's code or engine 0's fraction of t, loaded into
    --dsel only on the clock the pin changes, never mid edge
    signal dsel, dnext   : unsigned(7 downto 0);
    type frac_arr is array (natural range <>) of unsigned(7 downto 0);
    signal t_lo          : frac_arr(0 to ENGINES_N - 1);
    signal dtc_q         : std_logic;

    --tmr: the engines a host write reaches, what each engine alone would
    --make of its copy of the pins, and the engines off the vote
    signal tgt           : std_logic_vector(ENGINES_N - 1 downto 0);
    signal tmr, quiet    : std_logic;
    signal fault_pin     : std_logic;  --uo[6] shows the fault instead of pin 8
    signal n_o, n_d      : u32_arr(0 to ENGINES_N - 1);
    signal odd, tmr_fault : std_logic_vector(ENGINES_N - 1 downto 0);
    signal seu_cnt       : unsigned(15 downto 0);
    --copies of the pin registers, voted at the pads. in tmr mode copy k
    --takes only engine k's pins, so it goes wrong only with it
    signal out_c, dir_c, od_c : u32_arr(0 to ENGINES_N - 1);
    signal oc_n, dc_n, od_n : u32_arr(0 to ENGINES_N - 1);
    --the voted bits of the copies are kept flops, 30 a copy: out 4-17,
    --dir 10-17, od 10-17. the bits no pad sees are copy 0's, here
    signal cp_d, cp_q    : std_logic_vector(30 * ENGINES_N - 1 downto 0);
    signal out_x, dir_x  : u32;
    --only the pins that reach a pad are voted: out on 4-17, directions on
    --10-17
    constant VOTE_O : u32 := x"0003fff0";
    constant VOTE_D : u32 := x"0003fc00";
    --write lock on the latches, and the reads of an rx lo the last two
    --fetches
    signal lk_arm, lk_open : std_logic;
    signal prog_we       : std_logic;
    signal cfg_we        : std_logic_vector(ENGINES_N - 1 downto 0);
    signal rq            : std_logic_vector(1 downto 0);
    signal irq_any       : std_logic;
    --the flops that alone can stop or unvote the pads, three kept copies
    --each, voted, all taking the next value of the vote
    signal ctl_n, ctl_v  : std_logic_vector(3 downto 0);

    component pin_copies is
        generic (W : natural);
        port (
            clk, rst_n : in std_logic;
            d : in  std_logic_vector(W - 1 downto 0);
            q : out std_logic_vector(W - 1 downto 0)
        );
    end component;

    component tmr_copies is
        generic (W : natural);
        port (
            clk, rst_n : in std_logic;
            d : in  std_logic_vector(W - 1 downto 0);
            q : out std_logic_vector(W - 1 downto 0)
        );
    end component;

    component latch_regs is
        port (
            clk, rst_n, we : in std_logic;
            waddr : in  std_logic_vector(3 downto 0);
            wdata : in  std_logic_vector(15 downto 0);
            q     : out std_logic_vector(16 * 11 - 1 downto 0)
        );
    end component;

    component vernier_trim is
        port (
            din  : in  std_logic;
            sel  : in  std_logic_vector(3 downto 0);
            dout : out std_logic
        );
    end component;

    --the engine a host address points at, -1 if none
    function eng_of(a : unsigned(15 downto 0)) return integer is
    begin
        if a(15 downto 8) = x"81" and a(7) = '0' and to_integer(a(6 downto 5)) < ENGINES_N then
            return to_integer(a(6 downto 5));
        end if;
        return -1;
    end function;

    function maj(a, b, c : u32) return u32 is
    begin
        return (a and b) or (a and c) or (b and c);
    end function;

    function maj3(v : u32_arr) return u32 is
    begin
        if v'length >= 3 then
            return maj(v(v'low), v(v'low + 1), v(v'low + 2));
        end if;
        return v(v'low);
    end function;

    --what the uio pads drive from the pin registers: an open drain pin
    --only pulls low
    function pad_out(o, od : u32) return std_logic_vector is
    begin
        return std_logic_vector(o(17 downto 10) and not od(17 downto 10));
    end function;

    function pad_oe(o, d, od : u32) return std_logic_vector is
    begin
        return std_logic_vector(d(17 downto 10) and (not od(17 downto 10) or not o(17 downto 10)));
    end function;

    --a host write to a pin register's lo or hi word
    function host_pin(v : u32; a : unsigned(15 downto 0); lo : natural;
                      wr : std_logic; w : unsigned(15 downto 0)) return u32 is
        variable r : u32;
    begin
        r := v;
        if wr = '1' and a = lo then
            r(15 downto 0) := w;
        elsif wr = '1' and a = lo + 1 then
            r(17 downto 16) := w(1 downto 0);
        end if;
        return r;
    end function;
begin
    addr     <= bus_addr;
    wdat     <= bus_wdat;
    we       <= bus_we;
    re       <= bus_re;
    take     <= bus_take;
    bus_rdat <= rdat;

    --reset goes in at once and comes out on a clock
    rsync : process (clk, rst_n)
    begin
        if rst_n = '0' then
            rst_q <= "00";
        elsif rising_edge(clk) then
            rst_q <= rst_q(0) & '1';
        end if;
    end process;
    rst <= rst_q(1);

    prog_sel <= '1' when addr(15 downto 8) = x"00" else '0';

    --latches are written only with the lock open and every engine stopped
    prog_we <= we and prog_sel and lk_open and not (or enable);

    --in tmr mode a write to any engine's registers reaches all engines
    tgt_g : for e in 0 to ENGINES_N - 1 generate
        tgt(e) <= '1' when eng_of(addr) = e or (tmr = '1' and eng_of(addr) >= 0) else '0';
    end generate;

    --the host reads a bank through that engine's port while it is stopped
    rd_mux : for e in 0 to ENGINES_N - 1 generate
        prog_raddr(e) <= hr_addr when hr_sel(e) = '1' else pc_arr(e);
        pair_v(e) <= cfg(e).pair;
    end generate;

    u_prog : entity work.prog_mem
        generic map (ENGINES_N => ENGINES_N, PROG_DEPTH => PROG_DEPTH)
        port map (
            clk => clk, rst_n => rst, we => prog_we, waddr => addr(7 downto 0),
            wdata => wdat, pair => pair_v, raddr => prog_raddr, rdata => instr_arr
        );

    --pins as they are on the wires, then the synchroniser
    pad_p : process (all)
        variable p : u32;
    begin
        p := (others => '0');
        p(3 downto 0)   := unsigned(ui_in(7 downto 4));
        p(9 downto 4)   := pin_out(9 downto 4);
        p(17 downto 10) := unsigned(uio_in);
        p(18)           := ui_in(3);
        if x_and = '1' then
            p(19) := p(to_integer(xa)) and p(to_integer(xb));
        else
            p(19) := p(to_integer(xa)) xor p(to_integer(xb));
        end if;
        pad <= p;
    end process;

    tb24 <= tb(23 downto 0) & x"00";

    eng_g : for e in 0 to ENGINES_N - 1 generate
        bp_match(e) <= enable(e) and en_q(e) and bp_en(e) and bp_eq(e) and not rst_eng(e);
        eng_en(e)   <= en_q(e) and not bp_match(e);
        u_eng : entity work.engine
            generic map (FIFO_DEPTH => FIFO_DEPTH)
            port map (
                clk => clk, rst_n => rst, cfg => cfg(e),
                enable => eng_en(e), restart => rst_eng(e), flush => flush, start_pc => start_pc(e),
                pc_out => pc_arr(e), instr => instr_arr(e),
                vis => s2, prev => s3, pins_now => pin_out, tb24 => tb24,
                irq_in => irq,
                out_mask => om(e), out_val => ov(e), dir_mask => dm(e), dir_val => dv(e),
                irq_set => iset(e), irq_clr => iclr(e),
                tx_push => tx_push(e), tx_data => tx_word, tx_level => tx_lvl(e),
                rx_pop => rx_pop(e), rx_data => rx_data(e), rx_level => rx_lvl(e),
                tdc_hit => t_hit, tdc_rise => t_rise, tdc_stamp => t_stamp,
                t_frac => t_lo(e), y_lo => y_lo(e),
                pc_dbg => pc_dbg(e), f_dbg => f_dbg(e), st_dbg => open, ir_dbg => ir_arr(e)
            );
    end generate;

    --each engine's configuration, host registers 1-7 and 13-16, in latches
    cfg_g : for e in 0 to ENGINES_N - 1 generate
        signal q    : std_logic_vector(16 * 11 - 1 downto 0);
        signal slot : unsigned(3 downto 0);
        signal ok   : std_logic;
        function wd(v : std_logic_vector; n : natural) return unsigned is
            variable r : unsigned(15 downto 0);
        begin
            r := unsigned(v(16 * n + 15 downto 16 * n));
            return r;
        end function;
    begin
        slot <= resize(addr(4 downto 0) - 1, 4) when addr(4 downto 0) < 8
                else resize(addr(4 downto 0) - 6, 4);
        ok <= '1' when tgt(e) = '1' and ((addr(4 downto 0) >= 1 and addr(4 downto 0) <= 7)
                   or (addr(4 downto 0) >= 13 and addr(4 downto 0) <= 16)) else '0';
        cfg_we(e) <= we and ok and lk_open and not (or enable);
        u_cfg : latch_regs
            port map (clk => clk, rst_n => rst, we => cfg_we(e), waddr => std_logic_vector(slot),
                      wdata => wdat, q => q);
        cfg(e).in_base     <= wd(q, 0)(4 downto 0);
        cfg(e).out_base    <= wd(q, 0)(9 downto 5);
        cfg(e).out_count   <= wd(q, 0)(15 downto 10);
        cfg(e).set_base    <= wd(q, 1)(4 downto 0);
        cfg(e).set_count   <= wd(q, 1)(7 downto 5);
        cfg(e).side_base   <= wd(q, 1)(12 downto 8);
        cfg(e).side_n      <= wd(q, 1)(14 downto 13);
        cfg(e).side_opt    <= q(16 * 2 + 0);
        cfg(e).in_right    <= q(16 * 2 + 1);
        cfg(e).out_right   <= q(16 * 2 + 2);
        cfg(e).pair        <= q(16 * 2 + 3);
        cfg(e).jmp_pin     <= wd(q, 2)(8 downto 4);
        cfg(e).fjoin_tx    <= q(16 * 2 + 9);
        cfg(e).fjoin_rx    <= q(16 * 2 + 10);
        cfg(e).wrap_bottom <= wd(q, 3)(5 downto 0);
        cfg(e).wrap_top    <= wd(q, 3)(13 downto 8);
        cfg(e).push_thresh <= wd(q, 4)(5 downto 0);
        cfg(e).pull_thresh <= wd(q, 4)(13 downto 8);
        cfg(e).nco_inc     <= wd(q, 6) & wd(q, 5);
        cfg(e).lc_poly     <= wd(q, 8) & wd(q, 7);
        cfg(e).lc_msb      <= q(16 * 9 + 0);
        cfg(e).lc_out      <= q(16 * 9 + 1);
        cfg(e).lc_in       <= q(16 * 9 + 2);
        cfg(e).lc_nrzi     <= q(16 * 9 + 3);
        cfg(e).lc_diff     <= q(16 * 9 + 4);
        cfg(e).lc_ones     <= q(16 * 9 + 5);
        cfg(e).lc_stuff    <= wd(q, 9)(8 downto 6);
        cfg(e).pll_p       <= wd(q, 10)(3 downto 0);
        cfg(e).pll_i       <= wd(q, 10)(7 downto 4);
        cfg(e).pll_on      <= q(16 * 10 + 8);
    end generate;

    p4_in  <= pin_out(4) and not wdt_safe;
    uo3_in <= pin_out(5) and not wdt_safe;
    t_sel  <= '1' when addr(15 downto 4) = x"802" else '0';
    u_time : entity work.time_unit
        port map (
            clk => clk, rst_n => rst, pad => pad, tb24 => tb24,
            p4 => p4_in, dsel => dsel, fw => omq(0)(4), tf => t_lo(0), dnext => dnext,
            ch2_trim => ch2_trim,
            dout => dtc_q, a => addr(3 downto 0),
            we => we and t_sel, re => re and t_sel, wdat => wdat, rdat => t_dat,
            hit => t_hit, rise => t_rise, stamp => t_stamp, ring_cnt => ring_cnt
        );

    u_uo3_trim : vernier_trim
        port map (din => uo3_in, sel => std_logic_vector(uo3_trim), dout => uo3_q);

    tx_word <= unsigned(wdat) & unsigned(tx_lo(to_integer(addr(6 downto 5)) mod ENGINES_N));

    host_strobes : process (all)
    begin
        tx_push <= (others => '0');
        rx_pop  <= (others => '0');
        restart <= (others => '0');
        for k in 0 to ENGINES_N - 1 loop
            if tgt(k) = '1' then
                if we = '1' and addr(4 downto 0) = 9 then
                    tx_push(k) <= '1';
                end if;
                if take = '1' and rq(1) = '1' then
                    rx_pop(k) <= '1';
                end if;
                if we = '1' and addr(4 downto 0) = 0 then
                    restart(k) <= wdat(1);
                end if;
            end if;
        end loop;
    end process;
    --watchdog prescaler tick from tb low bits (/16, /1024, /65536, /4194304 -> 267 ns..17.8 s)
    wdt_tick <= '1' when (wdt_presc = "00" and tb(3 downto 0) = x"f")
                      or (wdt_presc = "01" and tb(9 downto 0) = "1111111111")
                      or (wdt_presc = "10" and tb(15 downto 0) = x"ffff")
                      or (wdt_presc = "11" and tb(21 downto 0) = "1111111111111111111111") else '0';
    wdt_kick <= '1' when (we = '1' and addr = x"8006" and wdat(15) = '1')
                      or (we = '1' and addr = x"8005")
                      or (wdt_auto = '1' and (we = '1' or re = '1')) else '0';
    wdt_exp  <= '1' when wdt_en = '1' and wdt_tick = '1' and wdt_cnt = 0 and wdt_kick = '0' else '0';
    wdt_rs   <= wdt_exp and wdt_mode;
    rs_w     <= '1' when (we = '1' and addr = x"8019") or wdt_rs = '1' else '0';
    crc_en   <= spi_crc_en;

    --what each engine's pins alone would make of its copy, and the vote
    vote : process (all)
        variable no, nd : u32_arr(0 to ENGINES_N - 1);
        variable vo, vd : u32;
    begin
        for k in 0 to ENGINES_N - 1 loop
            no(k) := (out_c(k) and not omq(k)) or (ovq(k) and omq(k));
            nd(k) := (dir_c(k) and not dmq(k)) or (dvq(k) and dmq(k));
        end loop;
        vo := maj3(no);
        vd := maj3(nd);
        --an engine is off the vote on a voted pin, or its copy is
        for k in 0 to ENGINES_N - 1 loop
            odd(k) <= to_std(((no(k) xor vo) and VOTE_O) /= 0 or ((nd(k) xor vd) and VOTE_D) /= 0
                             or ((out_c(k) xor pin_out) and VOTE_O) /= 0
                             or ((dir_c(k) xor pin_dir) and VOTE_D) /= 0
                             or ((od_c(k) xor pin_od) and VOTE_D) /= 0);
        end loop;
        n_o <= no; n_d <= nd;
    end process;

    --the next value of each copy: engines in order, the highest wins, in
    --tmr mode only its own engine on a voted pin, then the host
    pins_next : process (all)
        variable o, dr, m : u32;
        variable oc, dc, odc : u32_arr(0 to ENGINES_N - 1);
    begin
        for c in 0 to ENGINES_N - 1 loop
            o := out_c(c); dr := dir_c(c);
            for k in 0 to ENGINES_N - 1 loop
                o  := (o and not omq(k)) or (ovq(k) and omq(k));
                dr := (dr and not dmq(k)) or (dvq(k) and dmq(k));
            end loop;
            if tmr = '1' then
                o  := (o and not VOTE_O) or (n_o(c) and VOTE_O);
                dr := (dr and not VOTE_D) or (n_d(c) and VOTE_D);
            end if;
            oc(c) := o; dc(c) := dr; odc(c) := od_c(c);
        end loop;
        --a restart puts the copies back together on the vote
        if (or rst_eng) = '1' then
            o  := maj3(oc);
            dr := maj3(dc);
            m  := maj3(odc);
            for c in 0 to ENGINES_N - 1 loop
                oc(c)  := (oc(c) and not VOTE_O) or (o and VOTE_O);
                dc(c)  := (dc(c) and not VOTE_D) or (dr and VOTE_D);
                odc(c) := (odc(c) and not VOTE_D) or (m and VOTE_D);
            end loop;
        end if;
        for c in 0 to ENGINES_N - 1 loop
            oc(c)  := host_pin(oc(c), addr, 16#8010#, we, unsigned(wdat));
            dc(c)  := host_pin(dc(c), addr, 16#8012#, we, unsigned(wdat));
            odc(c) := host_pin(odc(c), addr, 16#8014#, we, unsigned(wdat));
        end loop;
        --bist fault injector: 0x8018 bits 13:12 (1/2/3 -> copy 0/1/2) flips
        --pin 4 of one copy only while tmr stays on and no fault is active
        if we = '1' and addr = x"8018" and tmr = '1' and wdat(0) = '1'
           and odd = (odd'range => '0') and tmr_fault = (tmr_fault'range => '0') then
            for c in 0 to ENGINES_N - 1 loop
                if unsigned(wdat(13 downto 12)) = c + 1 then
                    oc(c)(4) := not oc(c)(4);
                end if;
            end loop;
        end if;
        oc_n <= oc; dc_n <= dc; od_n <= odc;
    end process;

    copy_g : for k in 0 to ENGINES_N - 1 generate
        cp_d(30 * k + 13 downto 30 * k)      <= std_logic_vector(oc_n(k)(17 downto 4));
        cp_d(30 * k + 21 downto 30 * k + 14) <= std_logic_vector(dc_n(k)(17 downto 10));
        cp_d(30 * k + 29 downto 30 * k + 22) <= std_logic_vector(od_n(k)(17 downto 10));
        out_c(k) <= out_x(31 downto 18) & unsigned(cp_q(30 * k + 13 downto 30 * k)) & out_x(3 downto 0);
        dir_c(k) <= dir_x(31 downto 18) & unsigned(cp_q(30 * k + 21 downto 30 * k + 14)) & dir_x(9 downto 0);
        od_c(k)  <= to_unsigned(0, 14) & unsigned(cp_q(30 * k + 29 downto 30 * k + 22)) & to_unsigned(0, 10);
    end generate;
    u_pins : pin_copies
        generic map (W => 30 * ENGINES_N)
        port map (clk => clk, rst_n => rst, d => cp_d, q => cp_q);

    --the next value of each voted control flop, from the vote
    ctl_p : process (all)
        variable sf, tm, lo, fp : std_logic;
    begin
        sf := wdt_safe; tm := tmr; lo := lk_open; fp := fault_pin;
        if wdt_exp = '1' and wdt_mode = '0' then
            sf := '1';
        end if;
        --two consecutive writes open the lock, an engine running shuts it
        if we = '1' and addr = x"801b" and lk_arm = '1' and wdat = x"005a" then
            lo := '1';
        end if;
        if (or enable) = '1' then
            lo := '0';
        end if;
        if we = '1' and addr = x"8006" and (wdat(0) = '0' or wdat(15) = '1') then
            sf := '0';
        end if;
        if we = '1' and addr = x"8018" then
            tm := wdat(0);
            fp := wdat(1);
        end if;
        ctl_n <= fp & lo & tm & sf;
    end process;
    u_ctl : tmr_copies
        generic map (W => 4)
        port map (clk => clk, rst_n => rst, d => ctl_n, q => ctl_v);
    wdt_safe  <= ctl_v(0);
    tmr       <= ctl_v(1);
    lk_open   <= ctl_v(2);
    fault_pin <= ctl_v(3);

    main : process (clk, rst)
        variable nv : u32;
        variable irqv : std_logic_vector(7 downto 0);
        variable e : integer;
        variable w : unsigned(15 downto 0);
        variable dsum : unsigned(16 downto 0);
        variable bpc_n : unsigned(5 downto 0);
    begin
        if rst = '0' then
            scratch <= (others => '0');
            xa      <= (others => '0');
            xb      <= (others => '0');
            x_and   <= '0';
            t_rd    <= '0';
            out_x   <= (others => '0');
            dir_x   <= (others => '0');
            dsel    <= (others => '0');
            irq     <= (others => '0');
            tb      <= (others => '0');
            enable  <= (others => '0');
            en_q    <= (others => '0');
            bp_pc   <= (others => (others => '0'));
            bp_en   <= (others => '0');
            bp_hit  <= (others => '0');
            bp_eq   <= (others => '1');
            spi_crc_en  <= '0';
            spi_crc_err <= '0';
            spi_crc_cnt <= (others => '0');
            wr_cnt      <= (others => '0');
            wdt_load  <= (others => '1');
            wdt_cnt   <= (others => '1');
            wdt_en    <= '0';
            wdt_mode  <= '0';
            wdt_auto  <= '0';
            wdt_presc <= "00";
            wdt_fired <= '0';
            ch2_trim  <= to_unsigned(1, 4);
            uo3_trim  <= (others => '0');
            dac_val <= (others => '0');
            dac_acc <= (others => '0');
            dac_en  <= '0';
            dac_auto <= '0';
            dac_out <= '0';
            rst_eng <= (others => '0');
            flush   <= '0';
            quiet   <= '0';
            tmr_fault <= (others => '0');
            seu_cnt <= (others => '0');
            lk_arm  <= '0';
            rq      <= "00";
            ew      <= (others => (others => '0'));
            ew_on   <= (others => '0');
            omq <= (others => (others => '0')); ovq <= (others => (others => '0'));
            dmq <= (others => (others => '0')); dvq <= (others => (others => '0'));
            hr_addr <= (others => '0'); hr_sel <= (others => '0');
            hr_bank <= (others => '0'); hr_rd <= '0';
            hr_bank2 <= (others => '0'); hr_rd2 <= '0';
            s1 <= (others => '0'); s2 <= (others => '0'); s3 <= (others => '0');
        elsif rising_edge(clk) then
            tb <= tb + 1;
            s1 <= pad; s2 <= s1; s3 <= s2;
            en_q <= enable;
            w := unsigned(wdat);
            for k in 0 to ENGINES_N - 1 loop
                bpc_n := bp_pc(k);
                if we = '1' and tgt(k) = '1' and addr(4 downto 0) = 17 then
                    bpc_n := w(5 downto 0);
                end if;
                bp_eq(k) <= to_std(pc_arr(k) = bpc_n);
                if bp_match(k) = '1' then
                    enable(k) <= '0';
                    en_q(k)   <= '0';
                    bp_hit(k) <= '1';
                end if;
            end loop;
            --a frame cut short or garbled never strobes, so the host sees a
            --write it sent go missing by reading this back
            if we = '1' then
                wr_cnt <= wr_cnt + 1;
            end if;
            if crc_bad = '1' then
                spi_crc_err <= '1';
                if spi_crc_cnt /= x"ff" then
                    spi_crc_cnt <= spi_crc_cnt + 1;
                end if;
            end if;
            if wdt_en = '1' then
                if wdt_kick = '1' then
                    wdt_cnt <= wdt_load;
                elsif wdt_tick = '1' then
                    if wdt_cnt /= 0 then
                        wdt_cnt <= wdt_cnt - 1;
                    else
                        wdt_fired <= '1';
                        wdt_cnt   <= wdt_load;
                        if wdt_mode = '0' then
                            enable   <= (others => '0');
                            en_q     <= (others => '0');
                        else
                            enable   <= (others => '1');
                            bp_hit   <= (others => '0');
                        end if;
                    end if;
                end if;
            end if;
            if dac_en = '1' then
                dsum := ('0' & dac_acc) + ('0' & dac_val);
                dac_acc <= dsum(15 downto 0);
                dac_out <= dsum(16);
            else
                dac_acc <= (others => '0');
                dac_out <= '0';
            end if;
            if dac_auto = '1' and iset(0)(7) = '1' then
                dac_val <= y_lo(0);
            end if;
            rst_eng <= restart or (rst_eng'range => rs_w);
            flush   <= rs_w;
            omq <= om; ovq <= ov; dmq <= dm; dvq <= dv;
            hr_addr  <= addr(PCBITS - 1 downto 0);
            hr_bank  <= addr(7 downto 6);
            hr_rd    <= re and prog_sel;
            hr_bank2 <= hr_bank;
            hr_rd2   <= hr_rd;
            for k in 0 to ENGINES_N - 1 loop
                if enable(k) = '0' and prog_sel = '1' and to_integer(addr(7 downto 6)) = k then
                    hr_sel(k) <= '1';
                else
                    hr_sel(k) <= '0';
                end if;
            end loop;

            irqv := irq;
            for k in 0 to ENGINES_N - 1 loop
                irqv := irqv or iset(k);
            end loop;
            for k in 0 to ENGINES_N - 1 loop
                irqv := irqv and not iclr(k);
            end loop;
            --an engine newly off the vote is counted once until a resync
            --clears it. a restart clears the fault and the clock after it
            --compares pins the engines set before it, so neither counts
            quiet <= or rst_eng;
            if (or rst_eng) = '1' then
                tmr_fault <= (others => '0');
            elsif tmr = '1' and quiet = '0' then
                tmr_fault <= tmr_fault or odd;
                if (or (odd and not tmr_fault)) = '1' and seu_cnt /= x"ffff" then
                    seu_cnt <= seu_cnt + 1;
                end if;
            end if;
            if we = '1' then
                lk_arm <= to_std(addr = x"801b" and wdat = x"00a5");
            end if;
            if re = '1' then
                e := eng_of(addr);
                if e >= 0 and addr(4 downto 0) = 10 then
                    rq <= rq(0) & to_std(rx_lvl(e) /= 0);
                else
                    rq <= rq(0) & '0';
                end if;
            end if;
            if we = '1' then
                case to_integer(addr) is
                    when 16#8001# => scratch <= wdat;
                    when 16#8004# =>
                        spi_crc_en <= wdat(0);
                        if wdat(1) = '1' then
                            spi_crc_err <= '0';
                            spi_crc_cnt <= (others => '0');
                        end if;
                    when 16#8005# =>
                        wdt_load <= w(7 downto 0);
                        wdt_cnt  <= w(7 downto 0);
                    when 16#8006# =>
                        wdt_en    <= wdat(0);
                        wdt_mode  <= wdat(1);
                        wdt_auto  <= wdat(2);
                        wdt_presc <= w(5 downto 4);
                        if wdat(8) = '1' then
                            wdt_fired <= '0';
                        end if;
                        if wdat(15) = '1' then
                            wdt_cnt   <= wdt_load;
                            wdt_fired <= '0';
                        end if;
                    when 16#8016# =>
                        enable <= wdat(ENGINES_N - 1 downto 0);
                        bp_hit <= (others => '0');
                    when 16#8017# =>
                        xa    <= w(4 downto 0);
                        xb    <= w(12 downto 8);
                        x_and <= wdat(15);
                    when 16#8019# =>
                        enable   <= (others => wdat(0));
                        start_pc <= (others => w(13 downto 8));
                        bp_hit   <= (others => '0');
                    when 16#801c# => dac_val <= w;
                    when 16#801d# =>
                        dac_en   <= wdat(0);
                        dac_auto <= wdat(1);
                    when 16#801e# =>
                        for k in 0 to ENGINES_N - 1 loop
                            if wdat(k) = '1' and enable(k) = '0' then
                                en_q(k)   <= '1';
                                bp_hit(k) <= '0';
                            end if;
                        end loop;
                    when 16#801f# =>
                        ch2_trim <= w(3 downto 0);
                        uo3_trim <= w(7 downto 4);
                    when others => null;
                end case;
                for k in 0 to ENGINES_N - 1 loop
                    if tgt(k) = '1' then
                        case to_integer(addr(4 downto 0)) is
                            when 0 =>
                                enable(k)   <= wdat(0);
                                start_pc(k) <= w(13 downto 8);
                                bp_hit(k)   <= '0';
                            when 8 => tx_lo(k) <= wdat;
                            when 17 =>
                                bp_pc(k)  <= w(5 downto 0);
                                bp_en(k)  <= wdat(8);
                                bp_hit(k) <= '0';
                            when others => null;
                        end case;
                    end if;
                end loop;
            end if;
            out_x <= oc_n(0);
            dir_x <= dc_n(0);
            nv := maj3(oc_n);
            if nv(4) /= pin_out(4) then
                dsel <= dnext;
            end if;
            irq <= irqv;

            if re = '1' then
                t_rd    <= t_sel;
                reg_dat <= (others => '0');
                case to_integer(addr) is
                    when 16#8000# => reg_dat <= x"c10c";
                    when 16#8001# => reg_dat <= scratch;
                    when 16#8002# => reg_dat <= HW_REV;
                    when 16#8003# => reg_dat <= std_logic_vector(to_unsigned(ENGINES_N, 4)) & CAP_MASK;
                    when 16#8004# => reg_dat <= std_logic_vector(spi_crc_cnt) & "000000" & spi_crc_err & spi_crc_en;
                    when 16#8005# => reg_dat <= x"00" & std_logic_vector(wdt_cnt);
                    when 16#8007# => reg_dat <= x"00" & std_logic_vector(wr_cnt);
                    when 16#8008# => reg_dat <= "00" & std_logic_vector(ring_cnt);
                    when 16#8009# => reg_dat <= x"00" & CAP2_MASK;
                    when 16#8006# => reg_dat <= "000000" & wdt_safe & wdt_fired & "00" & std_logic_vector(wdt_presc) & "0" & wdt_auto & wdt_mode & wdt_en;
                    when 16#8010# => reg_dat <= std_logic_vector(pin_out(15 downto 0));
                    when 16#8011# => reg_dat <= "00000000000000" & std_logic_vector(pin_out(17 downto 16));
                    when 16#8012# => reg_dat <= std_logic_vector(pin_dir(15 downto 0));
                    when 16#8013# => reg_dat <= "00000000000000" & std_logic_vector(pin_dir(17 downto 16));
                    when 16#8016# => reg_dat <= std_logic_vector(resize(unsigned(enable), 16));
                    when 16#8017# => reg_dat <= x_and & "00" & std_logic_vector(xb) & "000" & std_logic_vector(xa);
                    when 16#8018# => reg_dat <= "0000000" & lk_open & "0" & std_logic_vector(resize(unsigned(tmr_fault), 3)) & "00" & fault_pin & tmr;
                    when 16#801a# => reg_dat <= std_logic_vector(seu_cnt);
                    when 16#801c# => reg_dat <= std_logic_vector(dac_val);
                    when 16#801d# => reg_dat <= "00000000000000" & dac_auto & dac_en;
                    when 16#801e# => reg_dat <= std_logic_vector(resize(unsigned(bp_hit), 16));
                    when 16#801f# => reg_dat <= "00000000" & std_logic_vector(uo3_trim) & std_logic_vector(ch2_trim);
                    when others => null;
                end case;
                for k in 0 to ENGINES_N - 1 loop
                    case to_integer(addr(4 downto 0)) is
                        when 0 =>
                            ew(k) <= std_logic_vector(pc_dbg(k)) & "000000000" & enable(k);
                        when 10 => ew(k) <= std_logic_vector(rx_data(k)(15 downto 0));
                        when 11 => ew(k) <= rx_hold(k);
                        when 12 =>
                            ew(k) <= std_logic_vector(pc_dbg(k)) & "0" & f_dbg(k)
                                   & "0" & std_logic_vector(rx_lvl(k)) & "0"
                                   & std_logic_vector(tx_lvl(k));
                        when 17 =>
                            ew(k) <= "000000" & bp_hit(k) & bp_en(k) & "00" & std_logic_vector(bp_pc(k));
                        when others => ew(k) <= (others => '0');
                    end case;
                end loop;
                e := eng_of(addr);
                if e >= 0 then
                    ew_on(e) <= '1';
                    if addr(4 downto 0) = 10 then
                        rx_hold(e) <= std_logic_vector(rx_data(e)(31 downto 16));
                    end if;
                end if;
            end if;
            for k in 0 to ENGINES_N - 1 loop
                if ew_on(k) = '1' then
                    reg_dat  <= ew(k);
                    ew_on(k) <= '0';
                end if;
            end loop;
        end if;
    end process;

    --program reads come from u_eng.ir (already registered) to keep prog_mem
    --off the reg_dat timing cone with identical 2-clock read latency
    rdat <= ir_arr(to_integer(hr_bank2) mod ENGINES_N) when hr_rd2 = '1'
            else t_dat when t_rd = '1' else reg_dat;

    --outputs
    irq_out : process (all)
        variable any : std_logic;
    begin
        any := '0';
        for k in 0 to ENGINES_N - 1 loop
            if rx_lvl(k) /= 0 then
                any := '1';
            end if;
        end loop;
        if tmr = '1' and (or tmr_fault) = '1' then
            any := '1';
        end if;
        if (or bp_hit) = '1' or spi_crc_err = '1' or wdt_fired = '1' then
            any := '1';
        end if;
        irq_any <= any;
    end process;
    host_irq <= irq_any;
    uo_out(0) <= '0';
    uo_out(1) <= irq_any;
    uo_out(2) <= dtc_q;
    --the pad voter: each pin that reaches a pad the 2 of 3 vote of its
    --copies, the rest copy 0's
    pin_out <= (maj3(out_c) and VOTE_O) or (out_c(0) and not VOTE_O);
    pin_dir <= (maj3(dir_c) and VOTE_D) or (dir_c(0) and not VOTE_D);
    pin_od  <= (maj3(od_c) and VOTE_D) or (od_c(0) and not VOTE_D);
    uo_out(3) <= uo3_q;
    uo_out(5 downto 4) <= "00" when wdt_safe = '1' else std_logic_vector(pin_out(7 downto 6));
    --with fault_pin set uo[6] is high while an engine is named off the vote
    uo_out(6) <= '0' when wdt_safe = '1' else (tmr and (or tmr_fault)) when fault_pin = '1' else pin_out(8);
    uo_out(7) <= '0' when wdt_safe = '1' else dac_out when dac_en = '1' else pin_out(9);
    uio_out <= pad_out(pin_out, pin_od);
    uio_oe  <= (others => '0') when wdt_safe = '1' else pad_oe(pin_out, pin_dir, pin_od);

    --proved by formal/top.sby: an open drain pin only ever pulls low, and
    --nothing drives a pin the host left as an input
    --psl default clock is rising_edge(clk);
    --psl od_only_pulls_low : assert always (uio_oe and uio_out and std_logic_vector(pin_od(17 downto 10))) = x"00";
    --psl oe_needs_dir : assert always (uio_oe and not std_logic_vector(pin_dir(17 downto 10))) = x"00";
    --v3.1/v3.2 properties: dac mux, pin 19 coincidence, debugger, crc, watchdog
    --psl dac_off_is_pin9 : assert always (wdt_safe = '0' and dac_en = '0') -> uo_out(7) = pin_out(9);
    --psl pin19_coinc : assert always (xa /= 19 and xb /= 19) -> ((x_and = '1' and pad(19) = (pad(to_integer(xa)) and pad(to_integer(xb)))) or (x_and = '0' and pad(19) = (pad(to_integer(xa)) xor pad(to_integer(xb)))));
    --psl dbg_step_one_clk : assert always (rst = '1' and enable(0) = '0' and we = '1' and addr = x"801e" and wdat(0) = '1' and wdt_exp = '0') -> next (rst = '0' or (en_q(0) = '1' and ((we = '1' and addr = x"801e" and wdat(0) = '1') or next (rst = '0' or en_q(0) = '0'))));
    --psl bp_eq_tracks_pc : assert always rst = '1' -> next (rst = '0' or bp_eq(0) = to_std(pc_dbg(0) = bp_pc(0)));
    --psl dbg_bp_halts : assert always (enable(0) = '1' and en_q(0) = '1' and bp_en(0) = '1' and bp_eq(0) = '1' and rst_eng(0) = '0' and we = '0' and wdt_rs = '0') -> (eng_en(0) = '0' and next (rst = '0' or (enable(0) = '0' and en_q(0) = '0' and bp_hit(0) = '1' and host_irq = '1')));
    --psl wdt_safe_forces_hiz : assert always wdt_safe = '1' -> (uio_oe = x"00" and uo_out(7 downto 2) = "000000");
    --psl wr_cnt_up : assert always (rst = '1' and we = '1') -> next (rst = '0' or wr_cnt = prev(wr_cnt) + 1);
    --psl wr_cnt_holds : assert always (rst = '1' and we = '0') -> next (rst = '0' or wr_cnt = prev(wr_cnt));
    --psl crc_bad_sets_err : assert always (rst = '1' and crc_bad = '1' and we = '0') -> next (rst = '0' or (spi_crc_err = '1' and host_irq = '1'));
    --v3.4: the voted control flops reset to 0, so the fault pin is off by
    --default, and take the host's writes (the vote is formal/tmr.sby's)
    --psl ctl_reset : assert always rst = '0' -> (wdt_safe = '0' and tmr = '0' and lk_open = '0' and fault_pin = '0');
    --psl tmr_write : assert always (rst = '1' and we = '1' and addr = x"8018") -> next (rst = '0' or (tmr = prev(wdat(0)) and fault_pin = prev(wdat(1))));
    --psl fault_pin_off : assert always fault_pin = '0' -> uo_out(6) = (pin_out(8) and not wdt_safe);
    --psl fault_pin_shows : assert always (fault_pin = '1' and tmr = '1' and wdt_safe = '0') -> uo_out(6) = to_std(tmr_fault /= "000");

    --tmr, also formal/top.sby: two engines that agree, with their copies,
    --set the pins that reach a pad whatever the third does, and the fault
    --names any engine off the vote on such a pin
    tmr_psl : if ENGINES_N = 3 generate
        --psl default clock is rising_edge(clk);
        --psl tmr_pair_01 : assert always (tmr = '1' and we = '0' and omq(0) = omq(1) and ovq(0) = ovq(1) and dmq(0) = dmq(1) and dvq(0) = dvq(1) and ((out_c(0) xor out_c(1)) and VOTE_O) = 0 and ((dir_c(0) xor dir_c(1)) and VOTE_D) = 0) -> next (rst = '0' or (((pin_out xor prev(n_o(0))) and VOTE_O) = 0 and ((pin_dir xor prev(n_d(0))) and VOTE_D) = 0));
        --psl tmr_pair_02 : assert always (tmr = '1' and we = '0' and omq(0) = omq(2) and ovq(0) = ovq(2) and dmq(0) = dmq(2) and dvq(0) = dvq(2) and ((out_c(0) xor out_c(2)) and VOTE_O) = 0 and ((dir_c(0) xor dir_c(2)) and VOTE_D) = 0) -> next (rst = '0' or (((pin_out xor prev(n_o(0))) and VOTE_O) = 0 and ((pin_dir xor prev(n_d(0))) and VOTE_D) = 0));
        --psl tmr_pair_12 : assert always (tmr = '1' and we = '0' and omq(1) = omq(2) and ovq(1) = ovq(2) and dmq(1) = dmq(2) and dvq(1) = dvq(2) and ((out_c(1) xor out_c(2)) and VOTE_O) = 0 and ((dir_c(1) xor dir_c(2)) and VOTE_D) = 0) -> next (rst = '0' or (((pin_out xor prev(n_o(1))) and VOTE_O) = 0 and ((pin_dir xor prev(n_d(1))) and VOTE_D) = 0));
        --psl tmr_fault_any : assert always (tmr = '1' and quiet = '0' and rst_eng = "000" and ((((n_o(0) xor n_o(1)) or (n_o(1) xor n_o(2))) and VOTE_O) /= 0 or (((n_d(0) xor n_d(1)) or (n_d(1) xor n_d(2))) and VOTE_D) /= 0)) -> next (rst = '0' or tmr_fault /= "000");
        --psl tmr_names_0 : assert always (tmr = '1' and quiet = '0' and rst_eng = "000" and (((n_o(0) xor n_o(1)) and (n_o(0) xor n_o(2)) and VOTE_O) /= 0 or ((n_d(0) xor n_d(1)) and (n_d(0) xor n_d(2)) and VOTE_D) /= 0)) -> next (rst = '0' or tmr_fault(0) = '1');
        --psl tmr_names_1 : assert always (tmr = '1' and quiet = '0' and rst_eng = "000" and (((n_o(1) xor n_o(0)) and (n_o(1) xor n_o(2)) and VOTE_O) /= 0 or ((n_d(1) xor n_d(0)) and (n_d(1) xor n_d(2)) and VOTE_D) /= 0)) -> next (rst = '0' or tmr_fault(1) = '1');
        --psl tmr_names_2 : assert always (tmr = '1' and quiet = '0' and rst_eng = "000" and (((n_o(2) xor n_o(0)) and (n_o(2) xor n_o(1)) and VOTE_O) /= 0 or ((n_d(2) xor n_d(0)) and (n_d(2) xor n_d(1)) and VOTE_D) /= 0)) -> next (rst = '0' or tmr_fault(2) = '1');
        --the copies: two that agree are the pads whatever the third holds, in
        --either mode. in tmr mode a copy off the vote names its engine, and
        --with tmr off copies that agree stay together
        --psl pad_pair_01 : assert always (wdt_safe = '0' and ((out_c(0) xor out_c(1)) and VOTE_O) = 0 and ((dir_c(0) xor dir_c(1)) and VOTE_D) = 0 and ((od_c(0) xor od_c(1)) and VOTE_D) = 0) -> (uo_out(5 downto 3) = std_logic_vector(out_c(0)(7 downto 5)) and (fault_pin = '1' or uo_out(6) = out_c(0)(8)) and (dac_en = '1' or uo_out(7) = out_c(0)(9)) and pin_out(9 downto 4) = out_c(0)(9 downto 4) and uio_out = pad_out(out_c(0), od_c(0)) and uio_oe = pad_oe(out_c(0), dir_c(0), od_c(0)));
        --psl pad_pair_02 : assert always (wdt_safe = '0' and ((out_c(0) xor out_c(2)) and VOTE_O) = 0 and ((dir_c(0) xor dir_c(2)) and VOTE_D) = 0 and ((od_c(0) xor od_c(2)) and VOTE_D) = 0) -> (uo_out(5 downto 3) = std_logic_vector(out_c(0)(7 downto 5)) and (fault_pin = '1' or uo_out(6) = out_c(0)(8)) and (dac_en = '1' or uo_out(7) = out_c(0)(9)) and pin_out(9 downto 4) = out_c(0)(9 downto 4) and uio_out = pad_out(out_c(0), od_c(0)) and uio_oe = pad_oe(out_c(0), dir_c(0), od_c(0)));
        --psl pad_pair_12 : assert always (wdt_safe = '0' and ((out_c(1) xor out_c(2)) and VOTE_O) = 0 and ((dir_c(1) xor dir_c(2)) and VOTE_D) = 0 and ((od_c(1) xor od_c(2)) and VOTE_D) = 0) -> (uo_out(5 downto 3) = std_logic_vector(out_c(1)(7 downto 5)) and (fault_pin = '1' or uo_out(6) = out_c(1)(8)) and (dac_en = '1' or uo_out(7) = out_c(1)(9)) and pin_out(9 downto 4) = out_c(1)(9 downto 4) and uio_out = pad_out(out_c(1), od_c(1)) and uio_oe = pad_oe(out_c(1), dir_c(1), od_c(1)));
        --psl copy_names_0 : assert always (tmr = '1' and quiet = '0' and rst_eng = "000" and (((out_c(0) xor pin_out) and VOTE_O) /= 0 or ((dir_c(0) xor pin_dir) and VOTE_D) /= 0 or ((od_c(0) xor pin_od) and VOTE_D) /= 0)) -> next (rst = '0' or tmr_fault(0) = '1');
        --psl copy_names_1 : assert always (tmr = '1' and quiet = '0' and rst_eng = "000" and (((out_c(1) xor pin_out) and VOTE_O) /= 0 or ((dir_c(1) xor pin_dir) and VOTE_D) /= 0 or ((od_c(1) xor pin_od) and VOTE_D) /= 0)) -> next (rst = '0' or tmr_fault(1) = '1');
        --psl copy_names_2 : assert always (tmr = '1' and quiet = '0' and rst_eng = "000" and (((out_c(2) xor pin_out) and VOTE_O) /= 0 or ((dir_c(2) xor pin_dir) and VOTE_D) /= 0 or ((od_c(2) xor pin_od) and VOTE_D) /= 0)) -> next (rst = '0' or tmr_fault(2) = '1');
        --psl fault_pin_names : assert always (fault_pin = '1' and tmr = '1' and quiet = '0' and rst_eng = "000" and odd /= "000" and we = '0') -> next (rst = '0' or wdt_safe = '1' or uo_out(6) = '1');
        --bist fault injector: single-copy flip leaves voted output unchanged,
        --names the chosen copy on the next clock, and is blocked while a fault
        --is already active
        --psl bist_pad_clean : assert always (we = '1' and addr = x"8018" and tmr = '1' and wdat(0) = '1' and odd = "000" and tmr_fault = "000" and rst_eng = "000") -> ((maj3(oc_n) xor maj3(n_o)) and VOTE_O) = 0;
        --psl bist_flips_0 : assert always (rst = '1' and we = '1' and addr = x"8018" and tmr = '1' and wdat(0) = '1' and odd = "000" and tmr_fault = "000" and rst_eng = "000" and wdat(13 downto 12) = "01") -> next (rst = '0' or ((out_c(0) xor pin_out) and VOTE_O) /= 0);
        --psl bist_flips_1 : assert always (rst = '1' and we = '1' and addr = x"8018" and tmr = '1' and wdat(0) = '1' and odd = "000" and tmr_fault = "000" and rst_eng = "000" and wdat(13 downto 12) = "10") -> next (rst = '0' or ((out_c(1) xor pin_out) and VOTE_O) /= 0);
        --psl bist_flips_2 : assert always (rst = '1' and we = '1' and addr = x"8018" and tmr = '1' and wdat(0) = '1' and odd = "000" and tmr_fault = "000" and rst_eng = "000" and wdat(13 downto 12) = "11") -> next (rst = '0' or ((out_c(2) xor pin_out) and VOTE_O) /= 0);
        --psl bist_blocked_when_fault : assert always (rst = '1' and we = '1' and addr = x"8018" and tmr = '1' and tmr_fault /= "000" and rst_eng = "000" and ((n_o(0) xor n_o(1)) and VOTE_O) = 0) -> next (rst = '0' or ((out_c(0) xor out_c(1)) and VOTE_O) = 0);
        --psl copies_stay_equal : assert always (tmr = '0' and out_c(0) = out_c(1) and out_c(1) = out_c(2) and dir_c(0) = dir_c(1) and dir_c(1) = dir_c(2) and od_c(0) = od_c(1) and od_c(1) = od_c(2)) -> next (out_c(0) = out_c(1) and out_c(1) = out_c(2) and dir_c(0) = dir_c(1) and dir_c(1) = dir_c(2) and od_c(0) = od_c(1) and od_c(1) = od_c(2));
        --and no latch is written with the lock shut or an engine running
        --psl lock_shuts_latches : assert always (lk_open = '0' or enable /= "000") -> (prog_we = '0' and cfg_we = "000");
    end generate;
end architecture;
