--one tdc channel behind a delay line. an edge shows on the first tap the
--clock after it came in, and how far down the line it got by then is the
--length of the run of taps at the new level. a majority of each tap and
--its neighbours irons out single bubbles, and taps past a clock's worth,
--older history, are masked off, which leaves a clean thermometer to turn
--into a count. the count over the taps a clock is
--the edge's fraction of a clock before the sample, and the stamp in 24.8
--clocks is ready four clocks on
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pemu_pkg.all;

entity tdc_chan is
    port (
        clk, rst_n : in  std_logic;
        snap  : in  std_logic_vector(TAPS - 1 downto 0);
        mask  : in  std_logic_vector(TAPS - 1 downto 0);  --the taps a clock
        recip : in  unsigned(10 downto 0);  --2^16 / cal
        tb24  : in  u32;
        hit   : out std_logic;              --a stamp, for this clock only
        rise  : out std_logic;
        code  : out unsigned(7 downto 0);   --taps, for the host
        stamp : out u32
    );
end entity;

architecture rtl of tdc_chan is
    signal code1   : unsigned(7 downto 0);
    signal first   : std_logic;
    signal e1, e2, e3 : std_logic;
    signal l1, l2, l3 : std_logic;
    signal code2, code3 : unsigned(7 downto 0);
    signal frac3   : unsigned(7 downto 0);
begin
    process (clk, rst_n)
        variable t   : std_logic_vector(TAPS + 1 downto 0);
        variable th  : std_logic_vector(TAPS - 1 downto 0);
        variable s   : unsigned(7 downto 0);
        variable p   : unsigned(18 downto 0);
        variable lvl : std_logic;
    begin
        if rst_n = '0' then
            first <= '0';
            e1 <= '0'; e2 <= '0'; e3 <= '0';
            l1 <= '0'; l2 <= '0'; l3 <= '0';
            code1 <= (others => '0');
            code2 <= (others => '0');
            code3 <= (others => '0');
            frac3 <= (others => '0');
            hit <= '0'; rise <= '0';
            code <= (others => '0');
            stamp <= (others => '0');
        elsif rising_edge(clk) then
            --1: the edge, and which taps are at its level, cleaned up
            lvl   := snap(0);
            first <= lvl;
            e1    <= lvl xor first;
            l1    <= lvl;
            t := (others => '0');
            t(0) := '1';
            for k in 0 to TAPS - 1 loop
                t(k + 1) := (snap(k) xnor lvl) and mask(k);
            end loop;
            for k in 0 to TAPS - 1 loop
                th(k) := (t(k) and t(k + 1)) or (t(k + 1) and t(k + 2)) or (t(k) and t(k + 2));
            end loop;
            --and the run's length: where it ends is one hot, and each bit of
            --the count an or of the ends that have it, a shallow tree
            s := (others => '0');
            for k in 0 to TAPS - 1 loop
                if th(k) = '1' and (k = TAPS - 1 or th(k + 1) = '0') then
                    s := s or to_unsigned(k + 1, 8);
                end if;
            end loop;
            code1 <= s;
            --2: a clock to keep the latency where the model has it
            code2 <= code1;
            e2 <= e1; l2 <= l1;
            --3: in 1/256 of a clock
            p := code2 * recip;
            if p(18 downto 16) /= 0 then
                frac3 <= (others => '1');
            else
                frac3 <= p(15 downto 8);
            end if;
            code3 <= code2;
            e3 <= e2; l3 <= l2;
            --4: back from the clock it was sampled on
            hit <= e3;
            if e3 = '1' then
                rise  <= l3;
                code  <= code3;
                stamp <= tb24 - to_unsigned(3 * 256, 32) - frac3;
            end if;
        end if;
    end process;
end architecture;

--the time unit: three channels and their delay lines, channel 0 on the pps
--pin and 1 and 2 on any pin. pin 31 on channel 1 is a ring oscillator: its
--edges land anywhere in a clock, so the longest count they make in a window
--is the taps a clock, which the host runs now and then to calibrate. a
--divider keeps 2^16 over that for the channels.
--and the way out: uo[2] goes through a delay of 0 to 255 units, the dtc,
--its code loaded on the clock the pin changes. the code is the host's, or
--with auto set and engine 0 moving the pin, engine 0's fraction of t times
--the units a clock, so an edge after wait time lands at t's fraction.
--host registers, 16 bit words from 0x8020:
--  +4k ch k: +0 stamp lo (holds hi), +1 stamp hi, +2 code 7:0 rise 8, +3 hits
--  +12 taps a clock, the ring overwrites it every window while it runs
--  +13 ch1 pin 4:0, ch2 pin 12:8. 29 the dtc's output, 30 the test pulse,
--      31 the ring (calibrates on ch1, or on ch2 when bg_cal is set)
--  +14 2^16 over the taps a clock. writing it sets the dtc's units a
--      clock 7:0, for auto
--  +15 dtc code 7:0. ch0 input 9:8: 0 pps, 1 ring, 2 test pulse. writing
--      15 set flips the test pulse, read back on 15. auto 10,
--      tdc_interleave 11 (ch2 takes ch1 delayed by half a tap),
--      bg_cal 12 (ch2 ring calibrates when ch1 is not on the ring),
--      ring_run 13 (the ring runs for its count alone)
--and the ring's edges, both ways, over each window, for 0x8008 in the core
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pemu_pkg.all;

entity time_unit is
    port (
        clk, rst_n : in  std_logic;
        pad   : in  u32;                    --the pins as they are, pps on 18
        tb24  : in  u32;
        p4    : in  std_logic;              --pin 4 as registered, into the dtc
        dsel  : in  unsigned(7 downto 0);   --the dtc code, held from the last edge
        ch2_trim : in unsigned(3 downto 0); --4-bit symmetric vernier trim on ch2
        fw    : in  std_logic;              --engine 0 moves pin 4 this clock
        tf    : in  unsigned(7 downto 0);   --engine 0's fraction of t
        dnext : out unsigned(7 downto 0);   --the code the next edge takes
        dout  : out std_logic;              --uo[2]
        a     : in  unsigned(3 downto 0);
        we, re : in std_logic;
        wdat  : in  std_logic_vector(15 downto 0);
        rdat  : out std_logic_vector(15 downto 0);
        hit, rise : out std_logic_vector(NCH - 1 downto 0);
        stamp : out u32_arr(0 to NCH - 1);
        ring_cnt : out unsigned(13 downto 0)  --the ring's edges in the last window
    );
end entity;

architecture rtl of time_unit is
    component tdc_line is
        generic (N : natural := TAPS);
        port (
            clk  : in  std_logic;
            din  : in  std_logic;
            snap : out std_logic_vector(N - 1 downto 0)
        );
    end component;

    component ring is
        port (rst_n, en : in std_logic; q : out std_logic);
    end component;

    component dtc is
        port (
            din  : in  std_logic;
            sel  : in  std_logic_vector(7 downto 0);
            dout : out std_logic
        );
    end component;

    component vernier_trim is
        port (
            din  : in  std_logic;
            sel  : in  std_logic_vector(3 downto 0);
            dout : out std_logic
        );
    end component;

    type snap_arr is array (0 to NCH - 1) of std_logic_vector(TAPS - 1 downto 0);
    type code_arr is array (0 to NCH - 1) of unsigned(7 downto 0);
    type sel_arr is array (1 to NCH - 1) of unsigned(4 downto 0);
    signal snap     : snap_arr;
    signal din      : std_logic_vector(NCH - 1 downto 0);
    signal hit_v, rise_v : std_logic_vector(NCH - 1 downto 0);
    signal code     : code_arr;
    signal stamp_v  : u32_arr(0 to NCH - 1);
    type mask_arr is array (0 to NCH - 1) of std_logic_vector(TAPS - 1 downto 0);
    signal cmask    : mask_arr;
    signal sel      : sel_arr;
    signal ring_on, ring_q : std_logic;
    signal ring1    : std_logic;            --the ring on ch1, which calibrates
    signal ring2    : std_logic;            --the ring on ch2 for background cal
    signal cal_en   : std_logic;
    signal cal_hit  : std_logic;
    signal cal_code : unsigned(7 downto 0);
    signal d1_half  : std_logic;            --ch1 delayed by half a tap
    signal interleave : std_logic;          --ch2 takes d1_half
    signal bg_cal   : std_logic;            --ch2 ring calibrates in background
    signal src      : u32;                  --what ch1 and ch2 pick from
    signal dq       : std_logic;
    signal pulse    : std_logic;
    signal dval     : unsigned(7 downto 0); --the host's code
    signal dauto    : std_logic;
    signal dcal     : unsigned(7 downto 0); --the dtc's units a clock
    signal dfq      : unsigned(7 downto 0); --engine 0's code, a clock late
    signal c0       : unsigned(1 downto 0);
    signal cal      : unsigned(7 downto 0);
    --kept by name, so the multicycle in pemu.sdc finds every bit of it
    attribute keep : boolean;
    attribute keep of cal : signal is true;
    signal recip    : unsigned(10 downto 0);
    signal win      : unsigned(13 downto 0);
    signal mx       : unsigned(7 downto 0);
    signal rem_v    : unsigned(8 downto 0);
    signal quo      : unsigned(16 downto 0);
    signal step     : unsigned(4 downto 0);
    type cnt_arr is array (0 to NCH - 1) of unsigned(15 downto 0);
    signal hits     : cnt_arr;
    signal hold     : std_logic_vector(15 downto 0);
    signal mask     : std_logic_vector(TAPS - 1 downto 0);
    signal ring_run : std_logic;
    signal ro_s     : std_logic_vector(2 downto 0);  --the ring's output, synchronised
    signal ro_cnt, ro_val : unsigned(13 downto 0);
begin
    --taps up to one past a clock's worth, shared by the channels
    mask_g : for i in 0 to TAPS - 1 generate
        mask(i) <= '1' when i <= to_integer(cal) + 1 else '0';
    end generate;

    ring1    <= '1' when sel(1) = 31 else '0';
    ring2    <= '1' when bg_cal = '1' and interleave = '0' and sel(2) = 31 and ring1 = '0' else '0';
    cal_en   <= ring1 or ring2;
    cal_hit  <= hit_v(1) when ring1 = '1' else hit_v(2);
    cal_code <= code(1) when ring1 = '1' else code(2);
    ring_on  <= '1' when ring1 = '1' or (interleave = '0' and sel(2) = 31) or c0 = 1 or ring_run = '1' else '0';
    u_ring : ring port map (rst_n => rst_n, en => ring_on, q => ring_q);
    src    <= ring_q & pulse & dq & pad(28 downto 0);
    din(0) <= ring_q when c0 = 1 else pulse when c0 = 2 else pad(18);
    din(1) <= src(to_integer(sel(1)));
    u_vtrim : vernier_trim port map (din => din(1), sel => std_logic_vector(ch2_trim), dout => d1_half);
    din(2) <= d1_half when interleave = '1' else src(to_integer(sel(2)));

    u_dtc : dtc port map (din => p4, sel => std_logic_vector(dsel), dout => dq);
    dout <= dq;

    dnext <= dfq when dauto = '1' and fw = '1' else dval;

    u_line0 : tdc_line generic map (N => TAPS) port map (clk => clk, din => din(0), snap => snap(0));
    u_line1 : tdc_line generic map (N => TAPS) port map (clk => clk, din => din(1), snap => snap(1));
    u_line2 : tdc_line generic map (N => TAPS) port map (clk => clk, din => din(2), snap => snap(2));

    --the ring has one edge in the line at a time, so it needs no mask
    cmask(0) <= mask;
    cmask(1) <= (others => '1') when ring1 = '1' else mask;
    cmask(2) <= (others => '1') when ring2 = '1' else mask;

    ch_g : for k in 0 to NCH - 1 generate
        u_ch : entity work.tdc_chan
            port map (
                clk => clk, rst_n => rst_n, snap => snap(k), mask => cmask(k), recip => recip,
                tb24 => tb24, hit => hit_v(k), rise => rise_v(k), code => code(k),
                stamp => stamp_v(k)
            );
    end generate;

    hit   <= hit_v;
    rise  <= rise_v;
    stamp <= stamp_v;
    ring_cnt <= ro_val;

    --proved by formal/top.sby: the ring's count holds between windows, takes
    --each edge once, and is what the window saw
    --psl default clock is rising_edge(clk);
    --psl ring_runs : assert always ring_run = '1' -> ring_on = '1';
    --psl ring_cnt_holds : assert always (rst_n = '1' and win /= 0) -> next (rst_n = '0' or ro_val = prev(ro_val));
    --psl ring_cnt_edge : assert always (rst_n = '1' and win /= 0 and ro_s(2) /= ro_s(1)) -> next (rst_n = '0' or ro_cnt = prev(ro_cnt) + 1);
    --psl ring_cnt_still : assert always (rst_n = '1' and win /= 0 and ro_s(2) = ro_s(1)) -> next (rst_n = '0' or ro_cnt = prev(ro_cnt));
    --psl ring_cnt_window : assert always (rst_n = '1' and win = 0 and ro_s(2) = ro_s(1)) -> next (rst_n = '0' or (ro_val = prev(ro_cnt) and ro_cnt = 0));

    process (clk, rst_n)
        variable r  : unsigned(8 downto 0);
        variable q  : unsigned(16 downto 0);
        variable qb : std_logic;
        variable k  : natural range 0 to 3;
        variable dp : unsigned(15 downto 0);
        variable rc : unsigned(13 downto 0);
    begin
        if rst_n = '0' then
            sel     <= (others => (others => '0'));
            cal     <= to_unsigned(92, 8);  --180 ps taps, the typical corner
            recip   <= to_unsigned(712, 11);
            win     <= (others => '0');
            mx      <= (others => '0');
            rem_v   <= (others => '0');
            quo     <= (others => '0');
            step    <= (others => '0');
            hits    <= (others => (others => '0'));
            hold    <= (others => '0');
            rdat    <= (others => '0');
            dval       <= (others => '0');
            dauto      <= '0';
            interleave <= '0';
            bg_cal     <= '0';
            dcal       <= to_unsigned(93, 8);  --180 ps units, as the taps
            dfq     <= (others => '0');
            c0      <= (others => '0');
            pulse   <= '0';
            ring_run <= '0';
            ro_s    <= (others => '1');  --the divider's output from reset
            ro_cnt  <= (others => '0');
            ro_val  <= (others => '0');
        elsif rising_edge(clk) then
            for c in 0 to NCH - 1 loop
                if hit_v(c) = '1' then
                    hits(c) <= hits(c) + 1;
                end if;
            end loop;

            --the code engine 0's t would give, taken alongside its pin
            --writes. t's fraction is a fraction of a clock in dtc units,
            --rounded, and a whole t a whole clock: its wait passes a clock
            --sooner than one with a fraction
            dp := tf * dcal + 128;
            if tf = 0 then
                dfq <= dcal;
            else
                dfq <= dp(15 downto 8);
            end if;

            --calibration: the longest ring count in each window
            win <= win + 1;
            if cal_en = '1' and cal_hit = '1' and cal_code > mx then
                mx <= cal_code;
            end if;
            if win = 0 then
                if cal_en = '1' and mx >= 32 then
                    cal <= mx;
                end if;
                mx <= (others => '0');
            end if;
            --the ring's rate: its edges either way in the same window. a
            --ring slow enough to sample has under 2^14 of them
            ro_s <= ro_s(1 downto 0) & ring_q;
            rc   := ro_cnt;
            if ro_s(2) /= ro_s(1) then
                rc := rc + 1;
            end if;
            if win = 0 then
                ro_val <= rc;
                ro_cnt <= (others => '0');
            else
                ro_cnt <= rc;
            end if;

            --2^16 / cal, one quotient bit a clock, over and over
            if step = 0 then
                rem_v <= (others => '0');
                quo   <= (others => '0');
                step  <= step + 1;
            else
                r := rem_v(7 downto 0) & '0';
                if step = 1 then
                    r(0) := '1';  --the numerator is a 1 and sixteen 0s
                end if;
                qb := '0';
                if r >= cal then
                    r  := r - cal;
                    qb := '1';
                end if;
                q := quo(15 downto 0) & qb;
                quo   <= q;
                rem_v <= r;
                if step = 17 then
                    if q(16 downto 11) /= 0 then
                        recip <= (others => '1');
                    else
                        recip <= q(10 downto 0);
                    end if;
                    step <= (others => '0');
                else
                    step <= step + 1;
                end if;
            end if;

            if we = '1' then
                case to_integer(a) is
                    when 12 => cal <= unsigned(wdat(7 downto 0));
                    when 13 =>
                        sel(1) <= unsigned(wdat(4 downto 0));
                        sel(2) <= unsigned(wdat(12 downto 8));
                    when 14 => dcal <= unsigned(wdat(7 downto 0));
                    when 15 =>
                        dval       <= unsigned(wdat(7 downto 0));
                        dauto      <= wdat(10);
                        interleave <= wdat(11);
                        bg_cal     <= wdat(12);
                        ring_run   <= wdat(13);
                        c0         <= unsigned(wdat(9 downto 8));
                        --the test pulse, one edge a write, a flop's delay
                        --after the clock on every line it is picked on
                        pulse <= pulse xor wdat(15);
                    when others => null;
                end case;
            end if;

            if re = '1' then
                k := to_integer(a(3 downto 2)) mod 4;
                rdat <= (others => '0');
                if a < 12 then
                    case to_integer(a(1 downto 0)) is
                        when 0 =>
                            rdat <= std_logic_vector(stamp_v(k)(15 downto 0));
                            hold <= std_logic_vector(stamp_v(k)(31 downto 16));
                        when 1 => rdat <= hold;
                        when 2 => rdat <= "0000000" & rise_v(k) & std_logic_vector(code(k));
                        when others => rdat <= std_logic_vector(hits(k));
                    end case;
                else
                    case to_integer(a) is
                        when 12 => rdat <= x"00" & std_logic_vector(cal);
                        when 13 => rdat <= "000" & std_logic_vector(sel(2)) & "000"
                                           & std_logic_vector(sel(1));
                        when 14 => rdat <= "00000" & std_logic_vector(recip);
                        when 15 => rdat <= pulse & "0" & ring_run & bg_cal & interleave & dauto
                                           & std_logic_vector(c0) & std_logic_vector(dval);
                        when others => null;
                    end case;
                end if;
            end if;
        end if;
    end process;
end architecture;
