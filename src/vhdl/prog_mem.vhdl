--program memory, one bank of PDEPTH instructions per engine in flops. the
--host writes any bank, each engine reads its own through a registered port,
--one clock behind the address like a synchronous sram
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pemu_pkg.all;

entity prog_mem is
    port (
        clk   : in  std_logic;
        we    : in  std_logic;
        waddr : in  unsigned(7 downto 0);  --bank in the top two bits
        wdata : in  word_t;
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
    begin
        if rising_edge(clk) then
            if we = '1' then
                mem(to_integer(waddr(7 downto 6)))(to_integer(waddr(5 downto 0))) <= wdata;
            end if;
            for e in 0 to ENGINES - 1 loop
                rdata(e) <= mem(e)(to_integer(raddr(e)));
            end loop;
        end if;
    end process;
end architecture;
