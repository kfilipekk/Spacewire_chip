--program memory, one bank of PDEPTH instructions per engine in flops. the
--host writes any bank, bank b at word address 64 * b. each engine reads
--through a registered port, a clock behind the address like an sram, from
--its own bank, or with pair set from the next bank for pc 32 and up, so two
--engines can share a 64 instruction program
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pemu_pkg.all;

entity prog_mem is
    port (
        clk   : in  std_logic;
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
begin
    process (clk)
        variable b : natural range 0 to ENGINES - 1;
    begin
        if rising_edge(clk) then
            if we = '1' then
                mem(to_integer(waddr(7 downto 6)))(to_integer(waddr(PABITS - 1 downto 0))) <= wdata;
            end if;
            for e in 0 to ENGINES - 1 loop
                b := e;
                if pair(e) = '1' and raddr(e)(PCBITS - 1) = '1' then
                    b := (e + 1) mod ENGINES;
                end if;
                rdata(e) <= mem(b)(to_integer(raddr(e)(PABITS - 1 downto 0)));
            end loop;
        end if;
    end process;
end architecture;
