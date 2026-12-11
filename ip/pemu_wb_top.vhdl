--wishbone b4 slave wrapper combining pemu_wb and parameterized pemu_core.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pemu_pkg.all;

entity pemu_wb_top is
    generic (
        ENGINES_N  : natural := ENGINES;
        PROG_DEPTH : natural := PDEPTH;
        FIFO_DEPTH : natural := FIFO_N
    );
    port (
        wb_clk_i : in  std_logic;
        wb_rst_i : in  std_logic;
        wb_adr_i : in  std_logic_vector(15 downto 0);
        wb_dat_i : in  std_logic_vector(15 downto 0);
        wb_dat_o : out std_logic_vector(15 downto 0);
        wb_we_i  : in  std_logic;
        wb_stb_i : in  std_logic;
        wb_cyc_i : in  std_logic;
        wb_ack_o : out std_logic;
        irq_o    : out std_logic;
        ui_in    : in  std_logic_vector(7 downto 0);
        uo_out   : out std_logic_vector(7 downto 0);
        uio_in   : in  std_logic_vector(7 downto 0);
        uio_out  : out std_logic_vector(7 downto 0);
        uio_oe   : out std_logic_vector(7 downto 0)
    );
end entity;

architecture rtl of pemu_wb_top is
    signal rst_n : std_logic;
    signal addr  : unsigned(15 downto 0);
    signal wdat, rdat : std_logic_vector(15 downto 0);
    signal we, re, take : std_logic;
begin
    rst_n <= not wb_rst_i;

    u_wb : entity work.pemu_wb
        port map (
            clk_i => wb_clk_i, rst_i => wb_rst_i,
            adr_i => wb_adr_i, dat_i => wb_dat_i, dat_o => wb_dat_o,
            we_i => wb_we_i, stb_i => wb_stb_i, cyc_i => wb_cyc_i, ack_o => wb_ack_o,
            bus_addr => addr, bus_wdat => wdat, bus_we => we, bus_re => re,
            bus_take => take, bus_rdat => rdat
        );

    u_core : entity work.pemu_core
        generic map (
            ENGINES_N  => ENGINES_N,
            PROG_DEPTH => PROG_DEPTH,
            FIFO_DEPTH => FIFO_DEPTH
        )
        port map (
            clk => wb_clk_i, rst_n => rst_n,
            ui_in => ui_in, uo_out => uo_out,
            uio_in => uio_in, uio_out => uio_out, uio_oe => uio_oe,
            bus_addr => addr, bus_wdat => wdat, bus_we => we, bus_re => re,
            bus_take => take, bus_rdat => rdat, host_irq => irq_o, crc_en => open
        );
end architecture;
