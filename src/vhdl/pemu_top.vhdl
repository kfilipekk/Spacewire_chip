--tiny tapeout top wrapper: spi host bridge wired to pemu_core.
--host map and pin layout live in pemu_core.vhdl.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pemu_pkg.all;

entity tt_um_kfilipekk_pemu is
    port (
        ui_in   : in  std_logic_vector(7 downto 0);
        uo_out  : out std_logic_vector(7 downto 0);
        uio_in  : in  std_logic_vector(7 downto 0);
        uio_out : out std_logic_vector(7 downto 0);
        uio_oe  : out std_logic_vector(7 downto 0);
        ena     : in  std_logic;
        clk     : in  std_logic;
        rst_n   : in  std_logic
    );
end entity;

architecture rtl of tt_um_kfilipekk_pemu is
    signal rst_q    : std_logic_vector(1 downto 0);
    signal rst      : std_logic;
    signal addr     : unsigned(15 downto 0);
    signal wdat, rdat : std_logic_vector(15 downto 0);
    signal we, re, take : std_logic;
    signal miso     : std_logic;
    signal host_irq : std_logic;
    signal crc_en, crc_bad : std_logic;
    signal core_uo  : std_logic_vector(7 downto 0);
begin
    --reset synchroniser for host_spi, matches pemu_core's release edge
    rsync : process (clk, rst_n)
    begin
        if rst_n = '0' then
            rst_q <= "00";
        elsif rising_edge(clk) then
            rst_q <= rst_q(0) & '1';
        end if;
    end process;
    rst <= rst_q(1);

    u_host : entity work.host_spi
        port map (
            clk => clk, rst_n => rst,
            sck => ui_in(0), mosi => ui_in(1), cs_n => ui_in(2), miso => miso,
            crc_en => crc_en, crc_bad => crc_bad,
            bus_addr => addr, bus_wdat => wdat, bus_we => we, bus_re => re,
            bus_take => take, bus_rdat => rdat
        );

    u_core : entity work.pemu_core
        generic map (
            ENGINES_N  => ENGINES,
            PROG_DEPTH => PDEPTH,
            FIFO_DEPTH => FIFO_N
        )
        port map (
            clk => clk, rst_n => rst_n,
            ui_in => ui_in, uo_out => core_uo,
            uio_in => uio_in, uio_out => uio_out, uio_oe => uio_oe,
            bus_addr => addr, bus_wdat => wdat, bus_we => we, bus_re => re,
            bus_take => take, bus_rdat => rdat, host_irq => host_irq,
            crc_en => crc_en, crc_bad => crc_bad
        );

    uo_out(0) <= miso;
    uo_out(1) <= host_irq;
    uo_out(7 downto 2) <= core_uo(7 downto 2);
end architecture;
