--the engine next to engine_spec. everything outside the engine comes in on
--stim, free every clock, and the engine has no reset, so its first state is
--any state at all. engine_eq.sv holds the asserts, psl would bring in the
--engine's own reset assumption
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pemu_pkg.all;
use work.spec_pkg.all;

entity engine_eq_core is
    port (
        clk    : in  std_logic;
        stim   : in  std_logic_vector(411 downto 0);
        inv_ok : out std_logic;                      --proved invariants hold
        st_eq  : out std_logic_vector(27 downto 0);  --state against the spec a clock ago
        out_eq : out std_logic_vector(11 downto 0)   --outputs against the spec now
    );
end entity;

architecture rtl of engine_eq_core is
    signal cfg : cfg_t;
    signal enable, restart, tx_push, rx_pop : std_logic;
    signal start_pc : unsigned(5 downto 0);
    signal instr : word_t;
    signal vis, prev, tb24, tx_data : u32;
    signal irq_in : std_logic_vector(7 downto 0);
    signal tdc_hit, tdc_rise : std_logic_vector(NCH - 1 downto 0);
    signal tdc_stamp : u32_arr(0 to NCH - 1);

    signal st_v, nx_v : std_logic_vector(ST_DBG_BITS - 1 downto 0);
    signal ir : word_t;
    signal pc_out, pc_dbg : unsigned(5 downto 0);
    signal f_dbg : std_logic;
    signal om, ov, dm, dv, rx_data : u32;
    signal iset, iclr : std_logic_vector(7 downto 0);
    signal tx_level, rx_level : unsigned(2 downto 0);
    signal s_om, s_ov, s_dm, s_dv : u32;
    signal s_iset, s_iclr : std_logic_vector(7 downto 0);

    signal want    : sst_t;   --the spec's next state, a clock on
    signal want_ir : word_t;  --the word fed for the next pc
    signal want_jtx, want_jrx : std_logic;

    function eqb(c : boolean) return std_logic is
    begin
        return to_std(c);
    end function;
begin
    stim_split : process (all)
        variable p : natural;
        variable c : cfg_t;
        procedure take(o : out unsigned) is
        begin
            o := unsigned(stim(p - 1 downto p - o'length));
            p := p - o'length;
        end procedure;
        procedure take_b(o : out std_logic) is
        begin
            o := stim(p - 1);
            p := p - 1;
        end procedure;
    begin
        p := 412;
        take(c.in_base); take(c.out_base); take(c.set_base); take(c.side_base);
        take(c.jmp_pin); take(c.out_count); take(c.set_count); take(c.side_n);
        take_b(c.side_opt); take_b(c.in_right); take_b(c.out_right); take_b(c.pair);
        take_b(c.fjoin_tx); take_b(c.fjoin_rx);
        take(c.wrap_top); take(c.wrap_bottom); take(c.push_thresh); take(c.pull_thresh);
        take(c.nco_inc); take(c.lc_poly);
        take_b(c.lc_msb); take_b(c.lc_out); take_b(c.lc_in); take_b(c.lc_nrzi);
        take_b(c.lc_diff); take_b(c.lc_ones); take(c.lc_stuff);
        take_b(c.pll_on); take(c.pll_p); take(c.pll_i);
        cfg <= c;
        enable <= stim(p - 1); restart <= stim(p - 2); p := p - 2;
        start_pc <= unsigned(stim(p - 1 downto p - 6)); p := p - 6;
        instr <= stim(p - 1 downto p - 16); p := p - 16;
        vis <= unsigned(stim(p - 1 downto p - 32)); p := p - 32;
        prev <= unsigned(stim(p - 1 downto p - 32)); p := p - 32;
        tb24 <= unsigned(stim(p - 1 downto p - 32)); p := p - 32;
        irq_in <= stim(p - 1 downto p - 8); p := p - 8;
        tx_push <= stim(p - 1); rx_pop <= stim(p - 2); p := p - 2;
        tx_data <= unsigned(stim(p - 1 downto p - 32)); p := p - 32;
        tdc_hit <= stim(p - 1 downto p - 3); p := p - 3;
        tdc_rise <= stim(p - 1 downto p - 3); p := p - 3;
        for k in 0 to NCH - 1 loop
            tdc_stamp(k) <= unsigned(stim(p - 1 downto p - 32)); p := p - 32;
        end loop;
    end process;

    dut : entity work.engine
        port map (
            clk => clk, rst_n => '1', cfg => cfg,
            enable => enable, restart => restart, start_pc => start_pc,
            pc_out => pc_out, instr => instr,
            vis => vis, prev => prev, pins_now => (others => '0'), tb24 => tb24,
            irq_in => irq_in,
            out_mask => om, out_val => ov, dir_mask => dm, dir_val => dv,
            irq_set => iset, irq_clr => iclr,
            tx_push => tx_push, tx_data => tx_data, tx_level => tx_level,
            rx_pop => rx_pop, rx_data => rx_data, rx_level => rx_level,
            tdc_hit => tdc_hit, tdc_rise => tdc_rise, tdc_stamp => tdc_stamp,
            y_lo => open,
            pc_dbg => pc_dbg, f_dbg => f_dbg, st_dbg => st_v, ir_dbg => ir
        );

    spec : entity work.engine_spec
        port map (
            cur => st_v, ir => ir, cfg => cfg,
            enable => enable, restart => restart, start_pc => start_pc,
            vis => vis, prev => prev, tb24 => tb24, irq_in => irq_in,
            tx_push => tx_push, tx_data => tx_data, rx_pop => rx_pop,
            tdc_hit => tdc_hit, tdc_rise => tdc_rise, tdc_stamp => tdc_stamp,
            nxt => nx_v,
            out_mask => s_om, out_val => s_ov, dir_mask => s_dm, dir_val => s_dv,
            irq_set => s_iset, irq_clr => s_iclr
        );

    hold : process (clk)
    begin
        if rising_edge(clk) then
            want     <= unpack(nx_v);
            want_ir  <= instr;
            want_jtx <= cfg.fjoin_tx and not cfg.fjoin_rx;
            want_jrx <= cfg.fjoin_rx and not cfg.fjoin_tx;
        end if;
    end process;

    check : process (all)
        variable g, w : sst_t;
    begin
        g := unpack(st_v);
        w := want;
        --invariants proved by engine.sby
        inv_ok <= eqb((g.to_cnt = 0 or g.to_cnt < g.to_v) and g.tx_n <= 4 and g.rx_n <= 4);

        st_eq(0)  <= eqb(g.pc = w.pc);
        st_eq(1)  <= eqb(g.x = w.x);
        st_eq(2)  <= eqb(g.y = w.y);
        st_eq(3)  <= eqb(g.isr = w.isr);
        st_eq(4)  <= eqb(g.osr = w.osr);
        st_eq(5)  <= eqb(g.isr_cnt = w.isr_cnt);
        st_eq(6)  <= eqb(g.osr_cnt = w.osr_cnt);
        st_eq(7)  <= eqb(g.t = w.t);
        st_eq(8)  <= eqb(g.to_v = w.to_v);
        st_eq(9)  <= eqb(g.to_cnt = w.to_cnt);
        st_eq(10) <= eqb(g.f = w.f);
        st_eq(11) <= eqb(g.delay = w.delay);
        st_eq(12) <= eqb(g.irq_wait = w.irq_wait);
        st_eq(13) <= eqb(g.nco = w.nco);
        st_eq(14) <= eqb(g.stsel = w.stsel);
        st_eq(15) <= eqb(g.edge = w.edge);
        st_eq(16) <= eqb(g.st_val = w.st_val);
        st_eq(17) <= eqb(g.st_ready = w.st_ready);
        st_eq(18) <= eqb(g.adj = w.adj);
        st_eq(19) <= eqb(g.crc = w.crc);
        st_eq(20) <= eqb(g.run = w.run);
        st_eq(21) <= eqb(g.last = w.last);
        st_eq(22) <= eqb(g.line = w.line);
        st_eq(23) <= eqb(g.tx_n = w.tx_n);
        st_eq(24) <= eqb(g.rx_n = w.rx_n);
        --only the entries below the level are state (including joined slots)
        st_eq(25) <= eqb((w.tx_n < 1 or g.tx(0) = w.tx(0)) and (w.tx_n < 2 or g.tx(1) = w.tx(1))
                         and (want_jtx = '0' or w.tx_n < 3 or g.rx(0) = w.rx(0))
                         and (want_jtx = '0' or w.tx_n < 4 or g.rx(1) = w.rx(1)));
        st_eq(26) <= eqb((w.rx_n < 1 or g.rx(0) = w.rx(0)) and (w.rx_n < 2 or g.rx(1) = w.rx(1))
                         and (want_jrx = '0' or w.rx_n < 3 or g.tx(0) = w.tx(0))
                         and (want_jrx = '0' or w.rx_n < 4 or g.tx(1) = w.tx(1)));
        --the early fetch: the word in flight is the one fed for pc_out
        st_eq(27) <= eqb(ir = want_ir);

        --pin values only count under their mask, as the top merges them
        out_eq(0)  <= eqb(om = s_om);
        out_eq(1)  <= eqb((ov and om) = s_ov);
        out_eq(2)  <= eqb(dm = s_dm);
        out_eq(3)  <= eqb((dv and dm) = s_dv);
        out_eq(4)  <= eqb(iset = s_iset);
        out_eq(5)  <= eqb(iclr = s_iclr);
        out_eq(6)  <= eqb(pc_out = unpack(nx_v).pc);  --fetch address is the next pc
        out_eq(7)  <= eqb(tx_level = g.tx_n);
        out_eq(8)  <= eqb(rx_level = g.rx_n);
        out_eq(9)  <= eqb(g.rx_n = 0 or rx_data = g.rx(0));
        out_eq(10) <= eqb(pc_dbg = g.pc);
        out_eq(11) <= eqb(f_dbg = g.f);
    end process;
end architecture;
