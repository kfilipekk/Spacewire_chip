--one engine clock as docs/isa.md and tools/iss.py state it, written from
--the model and not from engine.vhdl. the process follows Chip.step for one
--engine: the stamp unit, the nco and its loop, then Chip._exec with the
--model's helpers, the engine updating its registers in place as python does.
--what the model leaves to the host api (fifo ports, restart) is stated here
--as the chip's registers do it
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pemu_pkg.all;

package spec_pkg is
    type sst_t is record
        pc               : unsigned(5 downto 0);
        x, y, isr, osr   : u32;
        isr_cnt, osr_cnt : unsigned(5 downto 0);
        t                : u32;
        to_v, to_cnt     : unsigned(19 downto 0);
        f                : std_logic;
        delay            : unsigned(3 downto 0);
        irq_wait         : std_logic;  --the model keeps an index, only None or not is read
        nco              : u32;
        stsel            : unsigned(5 downto 0);
        edge             : unsigned(1 downto 0);
        st_val           : u32;
        st_ready         : std_logic;
        adj, crc         : u32;
        run              : unsigned(2 downto 0);
        last, line       : std_logic;
        tx, rx           : u32_arr(0 to 1);  --fifo entries below the level
        tx_n, rx_n       : unsigned(2 downto 0);
    end record;

    --the order engine.vhdl flattens its state in, high bits first
    function unpack(v : std_logic_vector(ST_DBG_BITS - 1 downto 0)) return sst_t;
    function pack(s : sst_t) return std_logic_vector;
end package;

package body spec_pkg is
    function unpack(v : std_logic_vector(ST_DBG_BITS - 1 downto 0)) return sst_t is
        variable s : sst_t;
        variable p : natural := ST_DBG_BITS;
        variable b : unsigned(0 downto 0);
        procedure take(o : out unsigned) is
        begin
            o := unsigned(v(p - 1 downto p - o'length));
            p := p - o'length;
        end procedure;
    begin
        take(s.pc); take(s.x); take(s.y); take(s.isr); take(s.osr);
        take(s.isr_cnt); take(s.osr_cnt); take(s.t); take(s.to_v); take(s.to_cnt);
        take(b); s.f := b(0);
        take(s.delay);
        take(b); s.irq_wait := b(0);
        take(s.nco); take(s.stsel); take(s.edge); take(s.st_val);
        take(b); s.st_ready := b(0);
        take(s.adj); take(s.crc); take(s.run);
        take(b); s.last := b(0);
        take(b); s.line := b(0);
        take(s.tx(0)); take(s.tx(1)); take(s.rx(0)); take(s.rx(1));
        take(s.tx_n); take(s.rx_n);
        return s;
    end function;

    function pack(s : sst_t) return std_logic_vector is
    begin
        return std_logic_vector(unsigned'(s.pc & s.x & s.y & s.isr & s.osr & s.isr_cnt &
            s.osr_cnt & s.t & s.to_v & s.to_cnt & s.f & s.delay & s.irq_wait &
            s.nco & s.stsel & s.edge & s.st_val & s.st_ready & s.adj & s.crc &
            s.run & s.last & s.line & s.tx(0) & s.tx(1) & s.rx(0) & s.rx(1) &
            s.tx_n & s.rx_n));
    end function;
end package body;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pemu_pkg.all;
use work.spec_pkg.all;

entity engine_spec is
    port (
        cur       : in  std_logic_vector(ST_DBG_BITS - 1 downto 0);
        ir        : in  word_t;  --the word at cur's pc
        cfg       : in  cfg_t;
        enable    : in  std_logic;
        restart   : in  std_logic;
        start_pc  : in  unsigned(5 downto 0);
        vis, prev : in  u32;
        tb24      : in  u32;
        irq_in    : in  std_logic_vector(7 downto 0);
        tx_push   : in  std_logic;
        tx_data   : in  u32;
        rx_pop    : in  std_logic;
        tdc_hit, tdc_rise : in std_logic_vector(NCH - 1 downto 0);
        tdc_stamp : in  u32_arr(0 to NCH - 1);
        nxt       : out std_logic_vector(ST_DBG_BITS - 1 downto 0);
        out_mask, out_val : out u32;  --val only counts under mask
        dir_mask, dir_val : out u32;
        irq_set, irq_clr  : out std_logic_vector(7 downto 0)
    );
end entity;

architecture spec of engine_spec is
begin
    step : process (all)
        variable s, e : sst_t;  --s as the clock starts, e as the model has it
        variable om, ov, dm, dv : u32;
        variable iset, iclr : std_logic_vector(7 downto 0);
        variable tick, stall, take_j, ok, side_en, lc : boolean;
        variable nx : unsigned(5 downto 0);
        variable has_nx : boolean;
        variable op : natural range 0 to 7;
        variable d : unsigned(3 downto 0);
        variable arg : unsigned(8 downto 0);
        variable fw : natural range 0 to 4;
        variable side, dly : unsigned(3 downto 0);
        variable rot, v, msk, r, cur_v : u32;
        variable inc : u32;
        variable sum : unsigned(32 downto 0);
        variable err : signed(31 downto 0);
        variable cnt : natural range 1 to 32;
        variable sel, sub : natural range 0 to 7;
        variable b : std_logic;
        variable tc : unsigned(20 downto 0);
        variable pushed, popped : boolean;
        variable push_v : u32;
        variable hit_k : boolean;
        variable join_tx, join_rx : boolean;
        variable tx_cap, rx_cap : natural range 0 to 4;
        variable tq, rq : u32_arr(0 to 3);

        --Chip._pins_field: count pins up from base, wrapping at 32. pin p
        --takes bit (p - base) mod 32 of the value when that is below count
        procedure pins_field(base : unsigned(4 downto 0); count : natural;
                             val : u32; m, o : out u32) is
            variable k : natural range 0 to 31;
        begin
            m := (others => '0');
            o := (others => '0');
            for p in 0 to 31 loop
                k := to_integer(to_unsigned(p, 5) - base);
                if k < count then
                    m(p) := '1';
                    o(p) := val(k);
                end if;
            end loop;
        end procedure;

        --the model's write list, applied in order onto the pins
        procedure write_out(base : unsigned(4 downto 0); count : natural; val : u32) is
            variable m, o : u32;
        begin
            pins_field(base, count, val, m, o);
            ov := (ov and not m) or o;
            om := om or m;
        end procedure;

        procedure write_dir(base : unsigned(4 downto 0); count : natural; val : u32) is
            variable m, o : u32;
        begin
            pins_field(base, count, val, m, o);
            dv := (dv and not m) or o;
            dm := dm or m;
        end procedure;

        --Chip._pin_edge
        impure function pin_edge return boolean is
            variable nb, wb : std_logic;
        begin
            if s.stsel >= 32 then
                return false;
            end if;
            nb := vis(to_integer(s.stsel(4 downto 0)));
            wb := prev(to_integer(s.stsel(4 downto 0)));
            return nb /= wb and ((nb = '1' and s.edge(0) = '1') or (nb = '0' and s.edge(1) = '1'));
        end function;

        --Chip._lc_run
        procedure lc_run(bit : std_logic) is
        begin
            if cfg.lc_ones = '1' then
                if bit = '1' then
                    e.run := e.run + 1 when e.run < 7 else e.run;
                else
                    e.run := "000";
                end if;
            else
                if bit = e.last then
                    e.run := e.run + 1 when e.run < 7 else e.run;
                else
                    e.run := "001";
                end if;
            end if;
            e.last := bit;
        end procedure;

        --Chip._lc_data
        procedure lc_data(bit : std_logic) is
        begin
            if cfg.lc_msb = '1' then
                if (e.crc(31) xor bit) = '1' then
                    e.crc := (e.crc(30 downto 0) & '0') xor cfg.lc_poly;
                else
                    e.crc := e.crc(30 downto 0) & '0';
                end if;
            else
                if (e.crc(0) xor bit) = '1' then
                    e.crc := ('0' & e.crc(31 downto 1)) xor cfg.lc_poly;
                else
                    e.crc := '0' & e.crc(31 downto 1);
                end if;
            end if;
            lc_run(bit);
            if cfg.lc_stuff /= 0 and e.run = cfg.lc_stuff then
                e.f := '1';
            end if;
        end procedure;

        --Chip._lc_send
        procedure lc_send(bit : std_logic) is
        begin
            if cfg.lc_nrzi = '1' then
                e.line := e.line xor (not bit);
            else
                e.line := bit;
            end if;
            if cfg.lc_diff = '1' then
                write_out(cfg.out_base, 2, (0 => e.line, 1 => not e.line, others => '0'));
            else
                write_out(cfg.out_base, 1, (0 => e.line, others => '0'));
            end if;
        end procedure;

        --Chip._lc_recv
        procedure lc_recv(p : std_logic; bit : out std_logic) is
        begin
            if cfg.lc_nrzi = '1' then
                bit := '1' when p = e.line else '0';
            else
                bit := p;
            end if;
            e.line := p;
        end procedure;

        --src_val with _read_stamp for 4
        procedure source(k : natural range 0 to 7; o : out u32) is
        begin
            case k is
                when 0 => o := rot;
                when 1 => o := e.x;
                when 2 => o := e.y;
                when 3 => o := (others => '0');
                when 4 => o := e.st_val; e.st_ready := '0';
                when 5 => o := tb24;
                when 6 => o := e.isr;
                when others => o := e.osr;
            end case;
        end procedure;

        --Chip._advance
        impure function advance return unsigned is
        begin
            if e.pc = cfg.wrap_top then
                return cfg.wrap_bottom;
            end if;
            return e.pc + 1;
        end function;

        function sat32(a : unsigned(5 downto 0); n : natural) return unsigned is
        begin
            if to_integer(a) + n > 32 then
                return to_unsigned(32, 6);
            end if;
            return to_unsigned(to_integer(a) + n, 6);
        end function;
    begin
        s := unpack(cur);
        e := s;
        om := (others => '0'); ov := (others => '0');
        dm := (others => '0'); dv := (others => '0');
        iset := (others => '0'); iclr := (others => '0');
        pushed := false; popped := false; push_v := (others => '0');
        tick := false;
        join_tx := cfg.fjoin_tx = '1' and cfg.fjoin_rx = '0';
        join_rx := cfg.fjoin_rx = '1' and cfg.fjoin_tx = '0';
        if join_tx then
            tx_cap := 4; rx_cap := 0;
        elsif join_rx then
            tx_cap := 0; rx_cap := 4;
        else
            tx_cap := 2; rx_cap := 2;
        end if;

        if enable = '1' then
            --Chip._stamp
            if s.st_ready = '0' then
                if s.stsel >= 32 then
                    for k in 0 to NCH - 1 loop
                        hit_k := s.stsel = 32 + k and tdc_hit(k) = '1' and
                                 ((tdc_rise(k) = '1' and s.edge(0) = '1') or
                                  (tdc_rise(k) = '0' and s.edge(1) = '1'));
                        if hit_k then
                            e.st_val := tdc_stamp(k);
                            e.st_ready := '1';
                        end if;
                    end loop;
                elsif pin_edge then
                    --seen SYNC clocks after the pin, whole clocks
                    e.st_val := tb24 - SYNC * 2 ** STAMP_FRAC;
                    e.st_ready := '1';
                end if;
            end if;

            --the nco and its loop
            if cfg.nco_inc /= 0 then
                inc := cfg.nco_inc + e.adj;
                sum := ('0' & e.nco) + ('0' & inc);
                tick := sum(32) = '1';
                e.nco := sum(31 downto 0);
                if cfg.pll_on = '1' and pin_edge then
                    err := signed(e.nco - x"80000000");
                    e.nco := e.nco - unsigned(shift_right(err, to_integer(cfg.pll_p)));
                    if cfg.pll_i /= 0 then
                        e.adj := e.adj - unsigned(shift_right(err, to_integer(cfg.pll_i)));
                    end if;
                end if;
            end if;

            --Chip._exec
            if e.delay /= 0 then
                e.delay := e.delay - 1;
            else
                op  := to_integer(unsigned(ir(15 downto 13)));
                d   := unsigned(ir(12 downto 9));
                arg := unsigned(ir(8 downto 0));

                --isa.side_delay
                fw := to_integer(cfg.side_n);
                if cfg.side_opt = '1' then
                    fw := fw + 1;
                end if;
                dly := d and (shift_left(to_unsigned(1, 4), 4 - fw) - 1);
                side := shift_right(d, 4 - fw);
                side_en := fw /= 0;
                if fw /= 0 and cfg.side_opt = '1' then
                    side_en := side(to_integer(cfg.side_n)) = '1';
                    side := side and (shift_left(to_unsigned(1, 4), to_integer(cfg.side_n)) - 1);
                end if;
                if side_en and cfg.side_n /= 0 then
                    write_out(cfg.side_base, to_integer(cfg.side_n), resize(side, 32));
                end if;

                rot := shift_right(vis, to_integer(cfg.in_base)) or
                       shift_left(vis, 32 - to_integer(cfg.in_base));
                has_nx := false;
                nx := (others => '0');
                stall := false;
                cnt := 32 when arg(4 downto 0) = 0 else to_integer(arg(4 downto 0));
                msk := shift_left(to_unsigned(1, 33), cnt)(31 downto 0) - 1;

                case op is
                    when 0 =>  --jmp
                        case to_integer(arg(8 downto 6)) is
                            when 0 => take_j := true;
                            when 1 => take_j := e.x = 0;
                            when 2 => take_j := e.x /= 0; e.x := e.x - 1;
                            when 3 => take_j := e.y = 0;
                            when 4 => take_j := e.y /= 0; e.y := e.y - 1;
                            when 5 => take_j := e.x /= e.y;
                            when 6 => take_j := vis(to_integer(cfg.jmp_pin)) = '1';
                            when others => take_j := e.f = '1'; e.f := '0';
                        end case;
                        if take_j then
                            has_nx := true;
                            nx := arg(5 downto 0);
                        end if;

                    when 1 =>  --wait
                        case to_integer(arg(7 downto 6)) is
                            when 0 => ok := vis(to_integer(arg(4 downto 0))) = arg(8);
                            when 1 => ok := rot(to_integer(arg(4 downto 0))) = arg(8);
                            when 2 =>
                                ok := irq_in(to_integer(arg(2 downto 0))) = arg(8);
                                if ok and arg(8) = '1' then
                                    iclr(to_integer(arg(2 downto 0))) := '1';
                                end if;
                            when others =>
                                case to_integer(arg(5 downto 0)) is
                                    when 0 => ok := tick;
                                    when 1 => ok := signed(tb24 - e.t) >= 0;
                                    when 2 => ok := e.st_ready = '1';
                                    when 3 => ok := e.tx_n /= 0 and not join_rx;
                                    when 4 => ok := e.rx_n < rx_cap;
                                    when others => ok := true;
                                end case;
                        end case;
                        stall := not ok;

                    when 2 =>  --in
                        sel := to_integer(arg(8 downto 6));
                        source(sel, v);
                        lc := sel = 0 and cnt = 1 and cfg.lc_in = '1';
                        if lc then
                            lc_recv(rot(0), b);
                            lc_data(b);
                            v := (0 => b, others => '0');
                        end if;
                        v := v and msk;
                        if cfg.in_right = '1' then
                            if cnt < 32 then
                                e.isr := shift_right(e.isr, cnt) or shift_left(v, 32 - cnt);
                            else
                                e.isr := v;
                            end if;
                        else
                            if cnt < 32 then
                                e.isr := shift_left(e.isr, cnt) or v;
                            else
                                e.isr := v;
                            end if;
                        end if;
                        e.isr_cnt := sat32(e.isr_cnt, cnt);

                    when 3 =>  --out
                        if cfg.out_right = '1' then
                            v := e.osr and msk;
                            e.osr := shift_right(e.osr, cnt) when cnt < 32 else (others => '0');
                        else
                            v := shift_right(e.osr, 32 - cnt) and msk;
                            e.osr := shift_left(e.osr, cnt) when cnt < 32 else (others => '0');
                        end if;
                        e.osr_cnt := sat32(e.osr_cnt, cnt);
                        case to_integer(arg(8 downto 6)) is
                            when 0 =>
                                if cnt = 1 and cfg.lc_out = '1' then
                                    lc_data(v(0));
                                    lc_send(v(0));
                                else
                                    write_out(cfg.out_base, cnt, v);
                                end if;
                            when 1 => e.x := v;
                            when 2 => e.y := v;
                            when 3 => null;
                            when 4 => write_dir(cfg.out_base, cnt, v);
                            when 5 => has_nx := true; nx := v(5 downto 0);
                            when 6 => e.t := v;
                            when others => e.isr := v; e.isr_cnt := to_unsigned(cnt, 6);
                        end case;

                    when 4 =>  --push, pull, irq
                        case to_integer(arg(8 downto 7)) is
                            when 0 =>
                                if not (arg(6) = '1' and e.isr_cnt < cfg.push_thresh) then
                                    if e.rx_n >= rx_cap then
                                        if arg(5) = '1' then
                                            stall := true;
                                        else
                                            e.f := '1';
                                            e.isr := (others => '0');
                                            e.isr_cnt := (others => '0');
                                        end if;
                                    else
                                        pushed := true;
                                        push_v := e.isr;
                                        e.isr := (others => '0');
                                        e.isr_cnt := (others => '0');
                                    end if;
                                end if;
                            when 1 =>
                                if not (arg(6) = '1' and e.osr_cnt < cfg.pull_thresh) then
                                    if e.tx_n = 0 or join_rx then
                                        if arg(5) = '1' then
                                            stall := true;
                                        else
                                            e.osr := e.x;
                                            e.osr_cnt := (others => '0');
                                        end if;
                                    else
                                        popped := true;
                                        e.osr := e.tx(0);
                                        e.osr_cnt := (others => '0');
                                    end if;
                                end if;
                            when 2 =>
                                if arg(6) = '1' then
                                    iclr(to_integer(arg(2 downto 0))) := '1';
                                elsif e.irq_wait = '0' then
                                    iset(to_integer(arg(2 downto 0))) := '1';
                                    if arg(5) = '1' then
                                        e.irq_wait := '1';
                                        stall := true;
                                    end if;
                                else
                                    stall := irq_in(to_integer(arg(2 downto 0))) = '1';
                                    if not stall then
                                        e.irq_wait := '0';
                                    end if;
                                end if;
                            when others => null;
                        end case;

                    when 5 =>  --mov
                        sel := to_integer(arg(2 downto 0));
                        source(sel, v);
                        case to_integer(arg(8 downto 6)) is
                            when 0 => cur_v := (others => '0');
                            when 1 => cur_v := e.x;
                            when 2 => cur_v := e.y;
                            when 3 => cur_v := e.t;
                            when 4 => cur_v := resize(e.pc, 32);
                            when 5 => cur_v := e.isr;
                            when 6 => cur_v := e.osr;
                            when others => cur_v := resize(e.to_v, 32);
                        end case;
                        case to_integer(arg(5 downto 4)) is
                            when 0 => r := v;
                            when 1 => r := not v;
                            when 2 => r := cur_v + v;
                            when others =>
                                r := cur_v - v;
                                e.f := '1' when cur_v < v else '0';
                        end case;
                        case to_integer(arg(8 downto 6)) is
                            when 0 => write_out(cfg.out_base, to_integer(cfg.out_count), r);
                            when 1 => e.x := r;
                            when 2 => e.y := r;
                            when 3 => e.t := r;
                            when 4 => has_nx := true; nx := r(5 downto 0);
                            when 5 => e.isr := r; e.isr_cnt := (others => '0');
                            when 6 => e.osr := r; e.osr_cnt := (others => '0');
                            when others => e.to_v := r(19 downto 0); e.to_cnt := (others => '0');
                        end case;

                    when 6 =>  --set
                        v := resize(arg(5 downto 0), 32);
                        case to_integer(arg(8 downto 6)) is
                            when 0 => write_out(cfg.set_base, to_integer(cfg.set_count), v);
                            when 1 => e.x := v;
                            when 2 => e.y := v;
                            when 3 => write_dir(cfg.set_base, to_integer(cfg.set_count), v);
                            when 4 => e.to_v := resize(arg(5 downto 0), 20); e.to_cnt := (others => '0');
                            when 5 => e.stsel := arg(5 downto 0); e.st_ready := '0';
                            when 6 => e.edge := arg(1 downto 0); e.st_ready := '0';
                            when others => e.f := arg(0);
                        end case;

                    when others =>  --ext
                        sub := to_integer(arg(8 downto 6));
                        if sub = 0 then
                            e.nco := (31 => arg(0), others => '0');
                            if arg(1) = '1' then
                                e.adj := (others => '0');
                            end if;
                        elsif sub = 1 then
                            if arg(0) = '1' then
                                lc_recv(rot(0), b);
                                e.f := '1' when b = e.last else '0';
                            else
                                b := not e.last;
                                lc_send(b);
                                e.f := '0';
                            end if;
                            e.run := "000";
                            lc_run(b);
                        elsif sub = 2 then
                            r := e.crc;
                            if arg(0) = '1' then
                                e.crc := e.x;
                            end if;
                            if arg(1) = '1' then
                                e.x := r;
                            end if;
                            if arg(2) = '1' then
                                e.run := "000"; e.last := '1'; e.line := '1';
                            end if;
                        end if;
                end case;

                if stall then
                    if e.to_v /= 0 then
                        --the model's count is unbounded, 21 bits never wrap
                        tc := ('0' & e.to_cnt) + 1;
                        if tc >= e.to_v then
                            e.to_cnt := (others => '0');
                            e.f := '1';
                            e.irq_wait := '0';
                            e.pc := advance;
                        else
                            e.to_cnt := tc(19 downto 0);
                        end if;
                    end if;
                else
                    e.to_cnt := (others => '0');
                    e.pc := nx when has_nx else advance;
                    e.delay := dly;
                end if;
            end if;
        end if;

        --fifos. model joined fifos as 4-word queues mapped onto (tx, rx)
        tq := (0 => e.tx(0), 1 => e.tx(1), 2 => e.rx(0), 3 => e.rx(1));
        rq := (0 => e.rx(0), 1 => e.rx(1), 2 => e.tx(0), 3 => e.tx(1));
        if popped then
            if join_tx then
                tq := (0 => tq(1), 1 => tq(2), 2 => tq(3), 3 => tq(3));
            else
                tq(0) := tq(1);
            end if;
            e.tx_n := e.tx_n - 1;
        end if;
        if tx_push = '1' and e.tx_n < tx_cap then
            tq(to_integer(e.tx_n(1 downto 0))) := tx_data;
            e.tx_n := e.tx_n + 1;
        end if;
        if join_tx then
            e.tx(0) := tq(0); e.tx(1) := tq(1);
            e.rx(0) := tq(2); e.rx(1) := tq(3);
        else
            e.tx(0) := tq(0); e.tx(1) := tq(1);
        end if;
        if rx_pop = '1' and s.rx_n /= 0 and not join_tx then
            if join_rx then
                rq := (0 => rq(1), 1 => rq(2), 2 => rq(3), 3 => rq(3));
            else
                rq(0) := rq(1);
            end if;
            e.rx_n := e.rx_n - 1;
        end if;
        if pushed then
            rq(to_integer(e.rx_n(1 downto 0))) := push_v;
            e.rx_n := e.rx_n + 1;
        end if;
        if join_rx then
            e.rx(0) := rq(0); e.rx(1) := rq(1);
            e.tx(0) := rq(2); e.tx(1) := rq(3);
        elsif not join_tx then
            e.rx(0) := rq(0); e.rx(1) := rq(1);
        end if;

        --restart: Engine.reset with the pc from the host, the fifos as they
        --were, and the engine running. the clock's pin and irq writes still
        --go out
        if restart = '1' then
            e.pc := start_pc;
            e.x := (others => '0'); e.y := (others => '0');
            e.isr := (others => '0'); e.isr_cnt := (others => '0');
            e.osr := (others => '0'); e.osr_cnt := to_unsigned(32, 6);
            e.t := (others => '0'); e.to_v := (others => '0');
            e.to_cnt := (others => '0'); e.f := '0'; e.delay := (others => '0');
            e.irq_wait := '0'; e.nco := (others => '0'); e.adj := (others => '0');
            e.crc := (others => '0'); e.run := (others => '0');
            e.last := '1'; e.line := '1';
            e.stsel := (others => '0'); e.edge := "01";
            e.st_val := (others => '0'); e.st_ready := '0';
            e.tx := s.tx; e.tx_n := s.tx_n;
            e.rx := s.rx; e.rx_n := s.rx_n;
        end if;

        nxt <= pack(e);
        out_mask <= om; out_val <= ov;
        dir_mask <= dm; dir_val <= dv;
        irq_set <= iset; irq_clr <= iclr;
    end process;
end architecture;
