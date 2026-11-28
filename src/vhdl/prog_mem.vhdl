--program memory, one bank of PDEPTH instructions per engine in flops. the
--host writes any bank, bank b at word address 64 * b. each engine reads its
--pc straight through, from its own bank, or with pair set from the next
--bank for pc 32 and up, so two engines can share a 64 instruction program.
--the engine lending its bank should be stopped, it shares the port
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pemu_pkg.all;

entity prog_mem is
    port (
        clk   : in  std_logic;
        rst_n : in  std_logic;
        we    : in  std_logic;
        waddr : in  unsigned(7 downto 0);
        wdata : in  word_t;
        pair  : in  std_logic_vector(ENGINES - 1 downto 0);
        raddr : in  paddr_arr(0 to ENGINES - 1);
        rdata : out word_arr(0 to ENGINES - 1)
    );
end entity;

architecture rtl of prog_mem is
    type bank_t is array (0 to PDEPTH - 1) of word_t;
    type mem_t  is array (0 to ENGINES - 1) of bank_t;
    signal mem : mem_t;
    signal bank_q : word_arr(0 to ENGINES - 1);
begin
    --cleared on reset, which costs nothing: every flop here has a reset pin
    --and it would be tied off otherwise
    process (clk, rst_n)
    begin
        if rst_n = '0' then
            mem <= (others => (others => (others => '0')));
        elsif rising_edge(clk) then
            if we = '1' then
                mem(to_integer(waddr(7 downto 6)))(to_integer(waddr(PABITS - 1 downto 0))) <= wdata;
            end if;
        end if;
    end process;

    --one read port a bank. a paired engine running in its upper half takes
    --the next bank's port, which is why the engine lending its bank stops
    rd : for e in 0 to ENGINES - 1 generate
        constant up : natural := (e + ENGINES - 1) mod ENGINES;  --engine below
        signal a    : unsigned(PABITS - 1 downto 0);
        signal q    : word_t;
    begin
        a <= raddr(up)(PABITS - 1 downto 0) when pair(up) = '1' and raddr(up)(PCBITS - 1) = '1'
             else raddr(e)(PABITS - 1 downto 0);
        q <= mem(e)(to_integer(a));
        bank_q(e) <= q;
    end generate;

    sel : for e in 0 to ENGINES - 1 generate
        rdata(e) <= bank_q((e + 1) mod ENGINES) when pair(e) = '1' and raddr(e)(PCBITS - 1) = '1'
                    else bank_q(e);
    end generate;
end architecture;
