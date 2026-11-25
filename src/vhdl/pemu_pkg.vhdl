--sizes and types shared by the whole design
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

package pemu_pkg is
    constant ENGINES : natural := 4;
    constant PDEPTH  : natural := 64;  --instructions per engine
    constant PABITS  : natural := 6;

    subtype word_t  is std_logic_vector(15 downto 0);
    subtype paddr_t is unsigned(PABITS - 1 downto 0);
    type word_arr  is array (natural range <>) of word_t;
    type paddr_arr is array (natural range <>) of paddr_t;
end package;
