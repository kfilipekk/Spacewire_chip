--one engine. a line for line copy of tools/iss.py, so a lockstep mismatch
--points at the same place in both. it reads its instruction straight from
--program memory at pc, works out the next state in one process and
--registers it in another. pin and irq writes go out to the top, which
--merges the engines, the highest numbered one winning a pin
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pemu_pkg.all;

entity engine is
    generic (
        FIFO_DEPTH : natural := FIFO_N
    );
    port (
        clk      : in  std_logic;
        rst_n    : in  std_logic;
        cfg      : in  cfg_t;
        enable   : in  std_logic;
        restart  : in  std_logic;              --pc to start_pc, state cleared
        flush    : in  std_logic := '0';       --with restart, the fifos emptied too
        start_pc : in  unsigned(5 downto 0);
        pc_out   : out paddr_t;
        instr    : in  word_t;                 --the word at pc_out
        vis      : in  u32;                    --synchronised pins
        prev     : in  u32;                    --the same a clock earlier
        pins_now : in  u32;                    --the shared pin out register
        tb24     : in  u32;
        irq_in   : in  std_logic_vector(7 downto 0);
        out_mask, out_val : out u32;
        dir_mask, dir_val : out u32;
        irq_set, irq_clr  : out std_logic_vector(7 downto 0);
        tx_push  : in  std_logic;
        tx_data  : in  u32;
        tx_level : out unsigned(2 downto 0);
        rx_pop   : in  std_logic;
        rx_data  : out u32;
        rx_level : out unsigned(2 downto 0);
        tdc_hit, tdc_rise : in std_logic_vector(NCH - 1 downto 0);
        tdc_stamp : in u32_arr(0 to NCH - 1);
        t_frac   : out unsigned(7 downto 0);   --t's fraction, for the dtc
        y_lo     : out unsigned(15 downto 0);  --y low word, for the dac
        pc_dbg   : out unsigned(5 downto 0);
        f_dbg    : out std_logic;
        --the state and the instruction in flight for formal/engine_eq, left
        --open in the chip
        st_dbg   : out std_logic_vector(ST_DBG_BITS - 1 downto 0);
        ir_dbg   : out word_t
    );
end entity;

architecture rtl of engine is
    type st_t is record
        pc       : unsigned(5 downto 0);
        x, y     : u32;
        isr, osr : u32;
        isr_cnt  : unsigned(5 downto 0);
        osr_cnt  : unsigned(5 downto 0);
        t        : u32;
        to_r     : unsigned(TO_BITS - 1 downto 0);
        to_cnt   : unsigned(TO_BITS - 1 downto 0);
        f        : std_logic;
        delay    : unsigned(3 downto 0);
        irq_wait : std_logic;
        nco      : u32;
        stsel    : unsigned(5 downto 0);
        edge     : std_logic_vector(1 downto 0);
        st_val   : u32;
        st_ready : std_logic;
        adj      : u32;                     --what the loop added to nco_inc
        crc      : u32;
        run      : unsigned(2 downto 0);    --equal bits in a row
        last     : std_logic;               --the last data bit
        line     : std_logic;               --the last level sent or seen
        tx, rx   : u32_arr(0 to FIFO_DEPTH - 1);
        tx_n, rx_n : unsigned(2 downto 0);
    end record;

    constant ST_RESET : st_t := (
        pc => (others => '0'), x => (others => '0'), y => (others => '0'),
        isr => (others => '0'), osr => (others => '0'),
        isr_cnt => (others => '0'), osr_cnt => to_unsigned(32, 6),
        t => (others => '0'), to_r => (others => '0'),
        to_cnt => (others => '0'), f => '0', delay => (others => '0'),
        irq_wait => '0', nco => (others => '0'), stsel => (others => '0'),
        edge => "01", st_val => (others => '0'), st_ready => '0',
        adj => (others => '0'), crc => (others => '0'), run => (others => '0'),
        last => '1', line => '1',
        tx => (others => (others => '0')), rx => (others => (others => '0')),
        tx_n => (others => '0'), rx_n => (others => '0'));

    constant JOIN_MAX : natural := minimum(2 * FIFO_DEPTH, 7);

    signal r, rin : st_t;
    signal ir     : word_t;  --the instruction at r.pc, fetched a clock early

    function rev(v : u32) return u32 is
        variable o : u32;
    begin
        for i in 0 to 31 loop
            o(i) := v(31 - i);
        end loop;
        return o;
    end function;

    function field(base : unsigned(4 downto 0); count : natural; v : u32;
                   want_mask : boolean) return u32 is
        variable m : u32 := (others => '0');
    begin
        if count >= 32 then
            m := (others => '1');
        elsif count > 0 then
            m := shift_left(to_unsigned(1, 32), count) - 1;
        end if;
        if want_mask then
            return rotate_left(m, to_integer(base));
        end if;
        return rotate_left(v and m, to_integer(base));
    end function;
begin
    --memory is read at the next pc, so the instruction is in a flop when its
    --clock comes and the read is off the execute path
    pc_out <= rin.pc;
    pc_dbg <= r.pc;
    f_dbg  <= r.f;
    ir_dbg <= ir;
    st_dbg <= std_logic_vector(unsigned'(r.pc & r.x & r.y & r.isr & r.osr & r.isr_cnt &
              r.osr_cnt & r.t & r.to_r & r.to_cnt & r.f & r.delay & r.irq_wait &
              r.nco & r.stsel & unsigned(r.edge) & r.st_val & r.st_ready & r.adj &
              r.crc & r.run & r.last & r.line & r.tx(0) & r.tx(1) & r.rx(0) &
              r.rx(1) & r.tx_n & r.rx_n));
    tx_level <= r.tx_n;
    t_frac   <= r.t(7 downto 0);
    y_lo     <= r.y(15 downto 0);
    rx_level <= r.rx_n;
    rx_data  <= r.rx(0);

    comb : process (all)
        variable v : st_t;
        variable op : natural range 0 to 7;
        variable d  : unsigned(3 downto 0);
        variable arg : unsigned(8 downto 0);
        variable field_w : natural range 0 to 4;
        variable side_en : boolean;
        variable side_v  : unsigned(3 downto 0);
        variable dly     : unsigned(3 downto 0);
        variable rot     : u32;
        variable nxt     : unsigned(5 downto 0);
        variable jump    : boolean;
        variable stall   : boolean;
        variable tick    : boolean;
        variable sum33   : unsigned(32 downto 0);
        variable add33   : unsigned(32 downto 0);
        variable sval, src_v, cur, res : u32;
        variable cnt     : natural range 1 to 32;
        variable msk     : u32;
        variable ok      : boolean;
        variable b       : natural range 0 to 31;
        variable st_now  : std_logic;
        variable st_v    : u32;
        variable om, ov, dm, dv : u32;
        variable iset_v, iclr_v : std_logic_vector(7 downto 0);
        variable popped  : boolean;
        variable pushed  : boolean;
        variable push_v  : u32;
        variable sxd     : signed(31 downto 0);
        variable idx     : natural range 0 to 7;
        variable dsel    : natural range 0 to 7;
        variable mop     : natural range 0 to 3;
        variable ssel    : natural range 0 to 7;
        variable in_src, sreg, sh_a, sh_b, b_in : u32;
        variable right   : std_logic;
        variable wr_on, wr_dir : boolean;
        variable wr_base : unsigned(4 downto 0);
        variable wr_cnt  : natural range 0 to 32;
        variable wr_val  : u32;
        variable pedge   : boolean;
        variable err     : signed(31 downto 0);
        variable lc_in_on : boolean;
        variable lcb     : std_logic;
        variable join_tx, join_rx : boolean;
        variable tx_cap, rx_cap : natural range 0 to 7;
        variable tx_w_v, rx_w_v : u32;
        variable rx_pop_go, tx_wr_en : boolean;
        variable tx_pos, rx_pos : unsigned(2 downto 0);

        --an instruction writes pins or dirs at most once, so it only asks
        --here and the one rotation happens after the decode
        procedure write_pins(base : unsigned(4 downto 0); count : natural;
                             value : u32; dirs : boolean) is
        begin
            wr_on := true; wr_dir := dirs; wr_base := base;
            wr_cnt := count; wr_val := value;
        end procedure;

        --line code unit, on one bit outs and ins to pins. data bits go
        --through the crc and the stuffing count, nrzi sits between the data
        --and the wire
        procedure lc_run(bv : std_logic; fresh : boolean) is
            variable n : unsigned(2 downto 0);
        begin
            n := r.run;
            if fresh then
                n := (others => '0');
            end if;
            if cfg.lc_ones = '1' and bv = '0' then
                n := (others => '0');
            elsif cfg.lc_ones = '0' and bv /= r.last then
                n := to_unsigned(1, 3);
            elsif n /= 7 then
                n := n + 1;
            end if;
            v.run  := n;
            v.last := bv;
        end procedure;

        procedure lc_data(bv : std_logic) is
            variable c : u32;
        begin
            if cfg.lc_msb = '1' then
                c := shift_left(r.crc, 1);
                if (r.crc(31) xor bv) = '1' then
                    c := c xor cfg.lc_poly;
                end if;
            else
                c := shift_right(r.crc, 1);
                if (r.crc(0) xor bv) = '1' then
                    c := c xor cfg.lc_poly;
                end if;
            end if;
            v.crc := c;
            lc_run(bv, false);
            if cfg.lc_stuff /= 0 and v.run = cfg.lc_stuff then
                v.f := '1';  --a stuff bit is due
            end if;
        end procedure;

        procedure lc_send(bv : std_logic) is
            variable ln  : std_logic;
            variable val : u32;
        begin
            ln := bv;
            if cfg.lc_nrzi = '1' then
                ln := r.line xor not bv;
            end if;
            v.line := ln;
            val := (0 => ln, 1 => not ln, others => '0');
            if cfg.lc_diff = '1' then
                write_pins(cfg.out_base, 2, val, false);
            else
                write_pins(cfg.out_base, 1, val, false);
            end if;
        end procedure;

        procedure lc_recv(p : std_logic; bv : out std_logic) is
        begin
            bv := p;
            if cfg.lc_nrzi = '1' then
                bv := not (p xor r.line);
            end if;
            v.line := p;
        end procedure;

        function sel_src(s : natural; rot_v, xv, yv, tbv, isrv, osrv, stv : u32) return u32 is
        begin
            case s is
                when 0 => return rot_v;
                when 1 => return xv;
                when 2 => return yv;
                when 3 => return (others => '0');
                when 4 => return stv;
                when 5 => return tbv;
                when 6 => return isrv;
                when others => return osrv;
            end case;
        end function;
    begin
        v  := r;
        om := (others => '0'); ov := (others => '0');
        dm := (others => '0'); dv := (others => '0');
        iset_v := (others => '0'); iclr_v := (others => '0');
        popped := false; pushed := false; push_v := (others => '0');
        wr_on := false; wr_dir := false; wr_base := (others => '0');
        wr_cnt := 0; wr_val := (others => '0');
        join_tx := cfg.fjoin_tx = '1' and cfg.fjoin_rx = '0';
        join_rx := cfg.fjoin_rx = '1' and cfg.fjoin_tx = '0';
        if join_tx then
            tx_cap := JOIN_MAX; rx_cap := 0;
        elsif join_rx then
            tx_cap := 0; rx_cap := JOIN_MAX;
        else
            tx_cap := FIFO_DEPTH; rx_cap := FIFO_DEPTH;
        end if;

        --stamp unit, a pin edge, ready the same clock it is seen, or a tdc
        --channel's stamp as it comes out. armed only while the engine runs,
        --like the nco
        b := to_integer(r.stsel(4 downto 0));
        pedge := r.stsel < 32 and vis(b) /= prev(b) and
                 ((vis(b) = '1' and r.edge(0) = '1') or (vis(b) = '0' and r.edge(1) = '1'));
        st_now := r.st_ready;
        st_v   := r.st_val;
        if enable = '1' and r.st_ready = '0' and pedge then
            st_now := '1';
            st_v   := tb24 - to_unsigned(SYNC * 2 ** STAMP_FRAC, 32);
        end if;
        for k in 0 to NCH - 1 loop
            if enable = '1' and r.st_ready = '0' and r.stsel = 32 + k and tdc_hit(k) = '1' and
               ((tdc_rise(k) = '1' and r.edge(0) = '1') or (tdc_rise(k) = '0' and r.edge(1) = '1')) then
                st_now := '1';
                st_v   := tdc_stamp(k);
            end if;
        end loop;
        v.st_ready := st_now;
        v.st_val   := st_v;

        --nco tick, running only while the engine does so its phase is
        --known from the start
        tick := false;
        if cfg.nco_inc /= 0 and enable = '1' then
            sum33 := ks_add(r.nco, ks_add(cfg.nco_inc, r.adj, '0')(31 downto 0), '0');
            tick  := sum33(32) = '1';
            v.nco := sum33(31 downto 0);
            if cfg.pll_on = '1' and pedge then
                --an edge should land half way between ticks. pull the phase
                --towards that, and with pll_i the rate too
                err   := signed(v.nco xor x"80000000");
                v.nco := v.nco - unsigned(shift_right(err, to_integer(cfg.pll_p)));
                if cfg.pll_i /= 0 then
                    v.adj := r.adj - unsigned(shift_right(err, to_integer(cfg.pll_i)));
                end if;
            end if;
        end if;

        op  := to_integer(unsigned(ir(15 downto 13)));
        d   := unsigned(ir(12 downto 9));
        arg := unsigned(ir(8 downto 0));

        if enable = '1' then
            if r.delay /= 0 then
                v.delay := r.delay - 1;
            else
                --side set and delay split the d field
                field_w := to_integer(cfg.side_n);
                if cfg.side_opt = '1' then
                    field_w := field_w + 1;
                end if;
                dly     := d and shift_right(to_unsigned(15, 4), field_w);
                side_v  := shift_right(d, 4 - field_w);
                side_en := field_w /= 0;
                if cfg.side_opt = '1' and field_w /= 0 then
                    side_en := side_v(to_integer(cfg.side_n)) = '1';
                    side_v(to_integer(cfg.side_n)) := '0';
                end if;
                if side_en and cfg.side_n /= 0 then
                    om := field(cfg.side_base, to_integer(cfg.side_n), resize(side_v, 32), true);
                    ov := field(cfg.side_base, to_integer(cfg.side_n), resize(side_v, 32), false);
                end if;

                rot   := rotate_right(vis, to_integer(cfg.in_base));

                --in and out are the only shifts and never run together, so
                --they share two left shifters. a right shift is a left
                --shift of the bits reversed, and a shift of 32 gives zero
                cnt    := 32 when arg(4 downto 0) = 0 else to_integer(arg(4 downto 0));
                msk    := (others => '1') when cnt = 32 else shift_left(to_unsigned(1, 32), cnt) - 1;
                in_src := sel_src(to_integer(arg(8 downto 6)), rot, r.x, r.y, tb24, r.isr, r.osr, st_v);
                lc_in_on := op = 2 and arg(8 downto 6) = 0 and arg(4 downto 0) = 1 and cfg.lc_in = '1';
                lcb := '0';
                if lc_in_on then
                    lc_recv(rot(0), lcb);
                    in_src(0) := lcb;
                end if;
                right  := cfg.in_right when op = 2 else cfg.out_right;
                sreg   := r.isr when op = 2 else r.osr;
                sh_a   := rev(sreg) when right = '1' else sreg;
                sh_a   := shift_left(sh_a, cnt);
                sh_a   := rev(sh_a) when right = '1' else sh_a;
                b_in   := (in_src and msk) when op = 2 else rev(r.osr);
                sh_b   := shift_left(b_in, 32 - cnt);
                sh_b   := sh_b when op = 2 else rev(sh_b);

                jump  := false;
                stall := false;
                nxt   := r.pc;

                case op is
                    when 0 =>  --jmp
                        nxt := arg(5 downto 0);
                        case to_integer(arg(8 downto 6)) is
                            when 0 => jump := true;
                            when 1 => jump := r.x = 0;
                            when 2 => jump := r.x /= 0; v.x := r.x - 1;
                            when 3 => jump := r.y = 0;
                            when 4 => jump := r.y /= 0; v.y := r.y - 1;
                            when 5 => jump := r.x /= r.y;
                            when 6 => jump := vis(to_integer(cfg.jmp_pin)) = '1';
                            when others => jump := r.f = '1'; v.f := '0';
                        end case;

                    when 1 =>  --wait
                        idx := to_integer(arg(2 downto 0));
                        case to_integer(arg(7 downto 6)) is
                            when 0 => ok := vis(to_integer(arg(4 downto 0))) = arg(8);
                            when 1 => ok := rot(to_integer(arg(4 downto 0))) = arg(8);
                            when 2 =>
                                ok := irq_in(idx) = arg(8);
                                if ok and arg(8) = '1' then
                                    iclr_v(idx) := '1';
                                end if;
                            when others =>
                                case to_integer(arg(5 downto 0)) is
                                    when 0 => ok := tick;
                                    when 1 =>
                                        sxd := signed(ks_add(tb24, not r.t, '1')(31 downto 0));
                                        ok  := sxd >= 0;
                                    when 2 => ok := st_now = '1';
                                    when 3 => ok := r.tx_n /= 0 and not join_rx;
                                    when 4 => ok := r.rx_n < rx_cap;
                                    when others => ok := true;
                                end case;
                        end case;
                        stall := not ok;

                    when 2 =>  --in
                        if arg(8 downto 6) = 4 then
                            v.st_ready := '0';
                        end if;
                        if right = '1' then
                            v.isr := sh_a or sh_b;
                        else
                            v.isr := sh_a or (in_src and msk);
                        end if;
                        if lc_in_on then
                            lc_data(lcb);
                        end if;
                        --seven bits, 32 + 32 would wrap the six bit count
                        if resize(r.isr_cnt, 7) + cnt > 32 then
                            v.isr_cnt := to_unsigned(32, 6);
                        else
                            v.isr_cnt := r.isr_cnt + cnt;
                        end if;

                    when 3 =>  --out
                        src_v := (r.osr and msk) when right = '1' else (sh_b and msk);
                        v.osr := sh_a;
                        --seven bits, 32 + 32 would wrap the six bit count
                        if resize(r.osr_cnt, 7) + cnt > 32 then
                            v.osr_cnt := to_unsigned(32, 6);
                        else
                            v.osr_cnt := r.osr_cnt + cnt;
                        end if;
                        case to_integer(arg(8 downto 6)) is
                            when 0 =>
                                if cfg.lc_out = '1' and cnt = 1 then
                                    lc_data(src_v(0));
                                    lc_send(src_v(0));
                                else
                                    write_pins(cfg.out_base, cnt, src_v, false);
                                end if;
                            when 1 => v.x := src_v;
                            when 2 => v.y := src_v;
                            when 4 => write_pins(cfg.out_base, cnt, src_v, true);
                            when 5 => nxt := src_v(5 downto 0); jump := true;
                            when 6 => v.t := src_v;
                            when 7 => v.isr := src_v; v.isr_cnt := to_unsigned(cnt, 6);
                            when others => null;
                        end case;

                    when 4 =>  --push, pull, irq
                        case to_integer(arg(8 downto 7)) is
                            when 0 =>
                                if not (arg(6) = '1' and r.isr_cnt < cfg.push_thresh) then
                                    if r.rx_n >= rx_cap then
                                        if arg(5) = '1' then
                                            stall := true;
                                        else
                                            v.f := '1';
                                            v.isr := (others => '0');
                                            v.isr_cnt := (others => '0');
                                        end if;
                                    else
                                        pushed := true;
                                        push_v := r.isr;
                                        v.isr := (others => '0');
                                        v.isr_cnt := (others => '0');
                                    end if;
                                end if;
                            when 1 =>
                                if not (arg(6) = '1' and r.osr_cnt < cfg.pull_thresh) then
                                    if r.tx_n = 0 or join_rx then
                                        if arg(5) = '1' then
                                            stall := true;
                                        else
                                            v.osr := r.x;
                                            v.osr_cnt := (others => '0');
                                        end if;
                                    else
                                        popped := true;
                                        v.osr := r.tx(0);
                                        v.osr_cnt := (others => '0');
                                    end if;
                                end if;
                            when 2 =>
                                idx := to_integer(arg(2 downto 0));
                                if arg(6) = '1' then
                                    iclr_v(idx) := '1';
                                elsif r.irq_wait = '0' then
                                    iset_v(idx) := '1';
                                    if arg(5) = '1' then
                                        v.irq_wait := '1';
                                        stall := true;
                                    end if;
                                else
                                    stall := irq_in(idx) = '1';
                                    if not stall then
                                        v.irq_wait := '0';
                                    end if;
                                end if;
                            when others => null;
                        end case;

                    when 5 =>  --mov
                        dsel := to_integer(arg(8 downto 6));
                        mop  := to_integer(arg(5 downto 4));
                        ssel := to_integer(arg(2 downto 0));
                        src_v := sel_src(ssel, rot, r.x, r.y, tb24, r.isr, r.osr, st_v);
                        if ssel = 4 then
                            v.st_ready := '0';
                        end if;
                        case dsel is
                            when 0 => cur := (others => '0');  --no arithmetic on pins
                            when 1 => cur := r.x;
                            when 2 => cur := r.y;
                            when 3 => cur := r.t;
                            when 4 => cur := resize(r.pc, 32);
                            when 5 => cur := r.isr;
                            when 6 => cur := r.osr;
                            when others => cur := resize(r.to_r, 32);
                        end case;
                        if mop = 3 then
                            add33 := ks_add(cur, not src_v, '1');
                        else
                            add33 := ks_add(cur, src_v, '0');
                        end if;
                        case mop is
                            when 0 => res := src_v;
                            when 1 => res := not src_v;
                            when 2 => res := add33(31 downto 0);
                            when others =>
                                --a borrow is no carry out of cur + not src + 1
                                res := add33(31 downto 0);
                                v.f := not add33(32);
                        end case;
                        case dsel is
                            when 0 => write_pins(cfg.out_base, to_integer(cfg.out_count), res, false);
                            when 1 => v.x := res;
                            when 2 => v.y := res;
                            when 3 => v.t := res;
                            when 4 => nxt := res(5 downto 0); jump := true;
                            when 5 => v.isr := res; v.isr_cnt := (others => '0');
                            when 6 => v.osr := res; v.osr_cnt := (others => '0');
                            when others => v.to_r := res(TO_BITS - 1 downto 0); v.to_cnt := (others => '0');
                        end case;

                    when 6 =>  --set
                        res := resize(arg(5 downto 0), 32);
                        case to_integer(arg(8 downto 6)) is
                            when 0 => write_pins(cfg.set_base, to_integer(cfg.set_count), res, false);
                            when 1 => v.x := res;
                            when 2 => v.y := res;
                            when 3 => write_pins(cfg.set_base, to_integer(cfg.set_count), res, true);
                            when 4 => v.to_r := res(TO_BITS - 1 downto 0); v.to_cnt := (others => '0');
                            when 5 => v.stsel := arg(5 downto 0); v.st_ready := '0';
                            when 6 => v.edge := std_logic_vector(arg(1 downto 0)); v.st_ready := '0';
                            when others => v.f := arg(0);
                        end case;

                    when others =>  --ext
                        case to_integer(arg(8 downto 6)) is
                            when 0 =>
                                --nco sync, bit 0 starts the phase half way
                                v.nco := (31 => arg(0), others => '0');
                                if arg(1) = '1' then
                                    v.adj := (others => '0');
                                end if;
                            when 1 =>
                                --a stuff bit, the opposite of the last data
                                --bit. sent, or taken in with f set if not
                                if arg(0) = '1' then
                                    lc_recv(rot(0), lcb);
                                    v.f := '1' when lcb = r.last else '0';
                                else
                                    lcb := not r.last;
                                    lc_send(lcb);
                                    v.f := '0';
                                end if;
                                lc_run(lcb, true);
                            when 2 =>
                                if arg(0) = '1' then
                                    v.crc := r.x;
                                end if;
                                if arg(1) = '1' then
                                    v.x := r.crc;
                                end if;
                                if arg(2) = '1' then
                                    v.run := (others => '0'); v.last := '1'; v.line := '1';
                                end if;
                            when others => null;
                        end case;
                end case;

                if wr_on then
                    if wr_dir then
                        dm := field(wr_base, wr_cnt, wr_val, true);
                        dv := field(wr_base, wr_cnt, wr_val, false);
                    else
                        ov := (ov and not field(wr_base, wr_cnt, wr_val, true))
                              or field(wr_base, wr_cnt, wr_val, false);
                        om := om or field(wr_base, wr_cnt, wr_val, true);
                    end if;
                end if;

                if stall then
                    if r.to_r /= 0 then
                        v.to_cnt := r.to_cnt + 1;
                        if r.to_cnt + 1 >= r.to_r then
                            v.to_cnt   := (others => '0');
                            v.f        := '1';
                            v.irq_wait := '0';
                            v.pc       := r.pc + 1 when r.pc /= cfg.wrap_top else cfg.wrap_bottom;
                        end if;
                    end if;
                else
                    v.to_cnt := (others => '0');
                    if jump then
                        v.pc := nxt;
                    elsif r.pc = cfg.wrap_top then
                        v.pc := cfg.wrap_bottom;
                    else
                        v.pc := r.pc + 1;
                    end if;
                    v.delay := dly;
                end if;
            end if;
        end if;

        --fifos: unified write bus and shift enables keep fjoin muxing small
        tx_w_v    := push_v when join_rx else tx_data;
        rx_w_v    := tx_data when join_tx else push_v;
        rx_pop_go := rx_pop = '1' and r.rx_n /= 0 and not join_tx;
        if popped then
            tx_pos := r.tx_n - 1;
        else
            tx_pos := r.tx_n;
        end if;
        if rx_pop_go then
            rx_pos := r.rx_n - 1;
        else
            rx_pos := r.rx_n;
        end if;
        tx_wr_en := tx_push = '1' and tx_pos < tx_cap;
        if popped or (rx_pop_go and join_rx) then
            for i in 0 to FIFO_DEPTH - 2 loop
                v.tx(i) := r.tx(i + 1);
            end loop;
            if popped and join_tx then
                v.tx(FIFO_DEPTH - 1) := r.rx(0);
            end if;
        end if;
        if rx_pop_go or (popped and join_tx) then
            for i in 0 to FIFO_DEPTH - 2 loop
                v.rx(i) := r.rx(i + 1);
            end loop;
            if rx_pop_go and join_rx then
                v.rx(FIFO_DEPTH - 1) := r.tx(0);
            end if;
        end if;
        for i in 0 to FIFO_DEPTH - 1 loop
            if (tx_wr_en and not join_rx and tx_pos = i)
               or (pushed and join_rx and rx_pos = i + FIFO_DEPTH) then
                v.tx(i) := tx_w_v;
            end if;
            if (pushed and not join_tx and rx_pos = i)
               or (tx_wr_en and join_tx and tx_pos = i + FIFO_DEPTH) then
                v.rx(i) := rx_w_v;
            end if;
        end loop;
        if tx_wr_en then
            v.tx_n := tx_pos + 1;
        else
            v.tx_n := tx_pos;
        end if;
        if pushed then
            v.rx_n := rx_pos + 1;
        else
            v.rx_n := rx_pos;
        end if;

        if restart = '1' then
            v := ST_RESET;
            v.pc := start_pc;
            v.tx := r.tx; v.tx_n := r.tx_n;
            v.rx := r.rx; v.rx_n := r.rx_n;
            if flush = '1' then
                v.tx_n := (others => '0');
                v.rx_n := (others => '0');
            end if;
        end if;

        rin <= v;
        out_mask <= om; out_val <= ov;
        dir_mask <= dm; dir_val <= dv;
        irq_set <= iset_v; irq_clr <= iclr_v;
    end process;

    --proved by formal/engine.sby, synthesis reads these as comments
    --psl default clock is rising_edge(clk);
    --psl reset_first : assume rst_n = '0';
    --psl fifo_levels : assert always r.tx_n <= JOIN_MAX and r.rx_n <= JOIN_MAX;
    --psl fjoin_tx_no_rx : assert always (cfg.fjoin_tx = '1' and cfg.fjoin_rx = '0' and r.rx_n = 0) -> next (rst_n = '0' or r.rx_n = 0);
    --psl fjoin_rx_no_tx : assert always (cfg.fjoin_rx = '1' and cfg.fjoin_tx = '0' and r.tx_n = 0) -> next (rst_n = '0' or r.tx_n = 0);
    --psl shift_counts : assert always r.isr_cnt <= 32 and r.osr_cnt <= 32;
    --psl timeout_count : assert always r.to_cnt = 0 or r.to_cnt < r.to_r;
    --psl quiet_when_off : assert always enable = '0' -> (out_mask = 0 and dir_mask = 0 and irq_set = x"00" and irq_clr = x"00");
    --psl held_when_off : assert always (enable = '0' and restart = '0') -> next (rst_n = '0' or r.pc = prev(r.pc));
    --psl delay_counts_down : assert always (enable = '1' and restart = '0' and r.delay /= 0) -> next (rst_n = '0' or (r.pc = prev(r.pc) and r.delay = prev(r.delay) - 1));

    regs : process (clk, rst_n)
    begin
        if rst_n = '0' then
            r  <= ST_RESET;
            ir <= (others => '0');
        elsif rising_edge(clk) then
            r  <= rin;
            ir <= instr;
        end if;
    end process;
end architecture;
