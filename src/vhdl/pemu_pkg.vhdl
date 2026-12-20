--sizes and types shared by the whole design
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

package pemu_pkg is
    constant ENGINES : natural := 3;
    constant PDEPTH  : natural := 32;  --instructions in each engine's bank
    constant PABITS  : natural := 5;
    constant PCBITS  : natural := 6;   --a paired engine runs into the next bank

    subtype word_t  is std_logic_vector(15 downto 0);
    subtype paddr_t is unsigned(PCBITS - 1 downto 0);
    type word_arr  is array (natural range <>) of word_t;
    type paddr_arr is array (natural range <>) of paddr_t;

    constant FIFO_N  : natural := 2;
    constant TO_BITS : natural := 20;  --timeouts up to 17 ms at 60 mhz
    subtype u32 is unsigned(31 downto 0);
    type u32_arr is array (natural range <>) of u32;

    --what the host sets per engine
    type cfg_t is record
        in_base, out_base, set_base, side_base, jmp_pin : unsigned(4 downto 0);
        out_count   : unsigned(5 downto 0);
        set_count   : unsigned(2 downto 0);
        side_n      : unsigned(1 downto 0);
        side_opt    : std_logic;
        in_right    : std_logic;
        out_right   : std_logic;
        pair        : std_logic;
        fjoin_tx    : std_logic;
        fjoin_rx    : std_logic;
        wrap_top    : unsigned(5 downto 0);
        wrap_bottom : unsigned(5 downto 0);
        push_thresh : unsigned(5 downto 0);
        pull_thresh : unsigned(5 downto 0);
        nco_inc     : u32;
        lc_poly     : u32;
        lc_msb, lc_out, lc_in, lc_nrzi, lc_diff, lc_ones : std_logic;
        lc_stuff    : unsigned(2 downto 0);
        pll_on      : std_logic;
        pll_p, pll_i : unsigned(3 downto 0);
    end record;
    type cfg_arr is array (natural range <>) of cfg_t;

    constant CFG_RESET : cfg_t := (
        in_base => (others => '0'), out_base => (others => '0'),
        set_base => (others => '0'), side_base => (others => '0'),
        jmp_pin => (others => '0'), out_count => to_unsigned(1, 6),
        set_count => to_unsigned(1, 3), side_n => (others => '0'),
        side_opt => '0', in_right => '1', out_right => '1', pair => '0',
        fjoin_tx => '0', fjoin_rx => '0',
        wrap_top => to_unsigned(31, 6), wrap_bottom => (others => '0'),
        push_thresh => to_unsigned(32, 6), pull_thresh => to_unsigned(32, 6),
        nco_inc => (others => '0'), lc_poly => (others => '0'),
        lc_msb => '0', lc_out => '0', lc_in => '0', lc_nrzi => '0',
        lc_diff => '0', lc_ones => '0', lc_stuff => (others => '0'),
        pll_on => '0', pll_p => (others => '0'), pll_i => (others => '0'));

    constant NCH  : natural := 3;    --tdc channels, 0 on the pps pin
    constant TAPS : natural := 192;  --a clock at the fast corner and some
    constant STAMP_FRAC : natural := 8;

    function to_std(b : boolean) return std_logic;
    function clog2(n : natural) return natural;
    --a + b + cin with the carry out on top, as a kogge-stone prefix: five
    --levels of carry instead of a 32 stage ripple
    function ks_add(a, b : u32; cin : std_logic) return unsigned;
    constant SYNC       : natural := 1;
    constant ST_DBG_BITS : natural := 500;  --an engine's state flattened
    constant HW_REV     : std_logic_vector(15 downto 0) := x"0340";
    constant CAP_MASK   : std_logic_vector(11 downto 0) := x"fff";
    --spi frame tmr, control tmr, fault pin, ring count, tmr bist fault injector
    constant CAP2_MASK  : std_logic_vector(7 downto 0) := x"1f";
end package;

package body pemu_pkg is
    function to_std(b : boolean) return std_logic is
    begin
        if b then
            return '1';
        end if;
        return '0';
    end function;

    function clog2(n : natural) return natural is
        variable r : natural := 0;
        variable v : natural := n - 1;
    begin
        while v > 0 loop
            r := r + 1;
            v := v / 2;
        end loop;
        return r;
    end function;

    function ks_add(a, b : u32; cin : std_logic) return unsigned is
        variable g, p, g2, p2 : std_logic_vector(32 downto 0);
        variable s : unsigned(32 downto 0);
        variable d : natural;
    begin
        --bit 0 of g and p is the carry in, so carries come out shifted by one
        g(0) := cin;
        p(0) := '0';
        for i in 0 to 31 loop
            g(i + 1) := a(i) and b(i);
            p(i + 1) := a(i) xor b(i);
        end loop;
        d := 1;
        while d < 33 loop
            g2 := g;
            p2 := p;
            for i in d to 32 loop
                g2(i) := g(i) or (p(i) and g(i - d));
                p2(i) := p(i) and p(i - d);
            end loop;
            g := g2;
            p := p2;
            d := 2 * d;
        end loop;
        for i in 0 to 31 loop
            s(i) := a(i) xor b(i) xor g(i);
        end loop;
        s(32) := g(32);
        return s;
    end function;
end package body;
