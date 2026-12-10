--program memory, one bank of PDEPTH instructions per engine, in latches. the
--host writes any bank, bank b at word address 64 * b. each engine reads its
--pc straight through, from its own bank, or with pair set from the next
--bank for pc 32 and up, so two engines can share a 64 instruction program.
--the engine lending its bank should be stopped, it shares the port
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pemu_pkg.all;

entity prog_mem is
    generic (
        ENGINES_N  : natural := ENGINES;
        PROG_DEPTH : natural := PDEPTH
    );
    port (
        clk   : in  std_logic;
        rst_n : in  std_logic;
        we    : in  std_logic;
        waddr : in  unsigned(7 downto 0);
        wdata : in  word_t;
        pair  : in  std_logic_vector(ENGINES_N - 1 downto 0);
        raddr : in  paddr_arr(0 to ENGINES_N - 1);
        rdata : out word_arr(0 to ENGINES_N - 1)
    );
end entity;

architecture rtl of prog_mem is
    component latch_mem is
        generic (WORDS : natural := 128; ABITS : natural := 7);
        port (
            clk   : in  std_logic;
            rst_n : in  std_logic;
            we    : in  std_logic;
            waddr : in  std_logic_vector(ABITS - 1 downto 0);
            wdata : in  std_logic_vector(15 downto 0);
            q     : out std_logic_vector(16 * WORDS - 1 downto 0)
        );
    end component;

    constant BANK_ABITS : natural := clog2(PROG_DEPTH);
    constant WORDS : natural := ENGINES_N * PROG_DEPTH;
    signal q_all  : std_logic_vector(16 * WORDS - 1 downto 0);
    signal wa     : unsigned(BANK_ABITS + 1 downto 0);
    signal bank_q : word_arr(0 to ENGINES_N - 1);

    function word(v : std_logic_vector; n : natural) return word_t is
    begin
        return v(16 * n + 15 downto 16 * n);
    end function;
begin
    --the bank in waddr 7:6, the word in the low bank bits
    wa <= waddr(7 downto 6) & waddr(BANK_ABITS - 1 downto 0);
    u_mem : latch_mem
        generic map (WORDS => WORDS, ABITS => BANK_ABITS + 2)
        port map (
            clk => clk, rst_n => rst_n, we => we and to_std(to_integer(waddr(7 downto 6)) < ENGINES_N),
            waddr => std_logic_vector(wa), wdata => wdata, q => q_all
        );

    --one read port a bank. a paired engine running in its upper half takes
    --the next bank's port, which is why the engine lending its bank stops
    rd : for e in 0 to ENGINES_N - 1 generate
        constant up : natural := (e + ENGINES_N - 1) mod ENGINES_N;  --engine below
        signal a    : unsigned(BANK_ABITS - 1 downto 0);
        signal q    : word_t;
    begin
        a <= raddr(up)(BANK_ABITS - 1 downto 0)
             when PROG_DEPTH < 2 ** PCBITS and pair(up) = '1' and raddr(up)(PCBITS - 1) = '1'
             else raddr(e)(BANK_ABITS - 1 downto 0);
        q <= word(q_all, e * PROG_DEPTH + to_integer(a));
        bank_q(e) <= q;
    end generate;

    sel : for e in 0 to ENGINES_N - 1 generate
        rdata(e) <= bank_q((e + 1) mod ENGINES_N)
                    when PROG_DEPTH < 2 ** PCBITS and pair(e) = '1' and raddr(e)(PCBITS - 1) = '1'
                    else bank_q(e);
    end generate;
end architecture;
