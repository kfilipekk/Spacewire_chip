--axi4-lite slave wrapper around parameterized pemu_core.
--32 bit axi data carries 16 bit register words in bits 15:0 at word aligned
--byte addresses (addr << 2). holds bus_re for two clocks to align rq and
--samples bus_rdat on the third clock, matching the core's read pipeline.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pemu_pkg.all;

entity pemu_axil_top is
    generic (
        ENGINES_N  : natural := ENGINES;
        PROG_DEPTH : natural := PDEPTH;
        FIFO_DEPTH : natural := FIFO_N;
        ADDR_W     : natural := 18
    );
    port (
        aclk          : in  std_logic;
        aresetn       : in  std_logic;
        s_axi_awaddr  : in  std_logic_vector(ADDR_W - 1 downto 0);
        s_axi_awvalid : in  std_logic;
        s_axi_awready : out std_logic;
        s_axi_wdata   : in  std_logic_vector(31 downto 0);
        s_axi_wstrb   : in  std_logic_vector(3 downto 0);
        s_axi_wvalid  : in  std_logic;
        s_axi_wready  : out std_logic;
        s_axi_bresp   : out std_logic_vector(1 downto 0);
        s_axi_bvalid  : out std_logic;
        s_axi_bready  : in  std_logic;
        s_axi_araddr  : in  std_logic_vector(ADDR_W - 1 downto 0);
        s_axi_arvalid : in  std_logic;
        s_axi_arready : out std_logic;
        s_axi_rdata   : out std_logic_vector(31 downto 0);
        s_axi_rresp   : out std_logic_vector(1 downto 0);
        s_axi_rvalid  : out std_logic;
        s_axi_rready  : in  std_logic;
        irq_o         : out std_logic;
        ui_in         : in  std_logic_vector(7 downto 0);
        uo_out        : out std_logic_vector(7 downto 0);
        uio_in        : in  std_logic_vector(7 downto 0);
        uio_out       : out std_logic_vector(7 downto 0);
        uio_oe        : out std_logic_vector(7 downto 0)
    );
end entity;

architecture rtl of pemu_axil_top is
    type st_t is (s_idle, s_wr, s_bwait, s_r0, s_r1, s_r2, s_rwait);
    signal st       : st_t;
    signal aw_got, w_got, ar_got : std_logic;
    signal aw_addr, ar_addr : unsigned(15 downto 0);
    signal w_data   : std_logic_vector(15 downto 0);
    signal w_strb   : std_logic_vector(1 downto 0);
    signal bvalid_q, rvalid_q : std_logic;
    signal rdata_q  : std_logic_vector(31 downto 0);

    signal baddr    : unsigned(15 downto 0);
    signal bwdat, brdat : std_logic_vector(15 downto 0);
    signal bwe, bre, btake : std_logic;
begin
    s_axi_awready <= not aw_got;
    s_axi_wready  <= not w_got;
    s_axi_arready <= not ar_got;
    s_axi_bvalid  <= bvalid_q;
    s_axi_bresp   <= "00";
    s_axi_rvalid  <= rvalid_q;
    s_axi_rresp   <= "00";
    s_axi_rdata   <= rdata_q;

    process (aclk)
    begin
        if rising_edge(aclk) then
            if aresetn = '0' then
                st       <= s_idle;
                aw_got   <= '0';
                w_got    <= '0';
                ar_got   <= '0';
                aw_addr  <= (others => '0');
                ar_addr  <= (others => '0');
                w_data   <= (others => '0');
                w_strb   <= (others => '0');
                bvalid_q <= '0';
                rvalid_q <= '0';
                rdata_q  <= (others => '0');
                baddr    <= (others => '0');
                bwdat    <= (others => '0');
                bwe      <= '0';
                bre      <= '0';
                btake    <= '0';
            else
                if aw_got = '0' and s_axi_awvalid = '1' then
                    aw_got  <= '1';
                    aw_addr <= unsigned(s_axi_awaddr(17 downto 2));
                end if;
                if w_got = '0' and s_axi_wvalid = '1' then
                    w_got  <= '1';
                    w_data <= s_axi_wdata(15 downto 0);
                    w_strb <= s_axi_wstrb(1 downto 0);
                end if;
                if ar_got = '0' and s_axi_arvalid = '1' then
                    ar_got  <= '1';
                    ar_addr <= unsigned(s_axi_araddr(17 downto 2));
                end if;

                bwe   <= '0';
                btake <= '0';

                case st is
                    when s_idle =>
                        if aw_got = '1' and w_got = '1' then
                            baddr  <= aw_addr;
                            bwdat  <= w_data;
                            bwe    <= w_strb(0) or w_strb(1);
                            aw_got <= '0';
                            w_got  <= '0';
                            st     <= s_wr;
                        elsif ar_got = '1' then
                            baddr  <= ar_addr;
                            bre    <= '1';
                            ar_got <= '0';
                            st     <= s_r0;
                        end if;
                    when s_wr =>
                        bvalid_q <= '1';
                        st       <= s_bwait;
                    when s_bwait =>
                        if s_axi_bready = '1' then
                            bvalid_q <= '0';
                            st       <= s_idle;
                        end if;
                    when s_r0 =>
                        --second re cycle so core rq lines up for take
                        st <= s_r1;
                    when s_r1 =>
                        bre <= '0';
                        st  <= s_r2;
                    when s_r2 =>
                        --third clock after first re, core read data settled
                        rdata_q  <= x"0000" & brdat;
                        rvalid_q <= '1';
                        btake    <= '1';
                        st       <= s_rwait;
                    when s_rwait =>
                        if s_axi_rready = '1' then
                            rvalid_q <= '0';
                            st       <= s_idle;
                        end if;
                end case;
            end if;
        end if;
    end process;

    u_core : entity work.pemu_core
        generic map (
            ENGINES_N  => ENGINES_N,
            PROG_DEPTH => PROG_DEPTH,
            FIFO_DEPTH => FIFO_DEPTH
        )
        port map (
            clk => aclk, rst_n => aresetn,
            ui_in => ui_in, uo_out => uo_out,
            uio_in => uio_in, uio_out => uio_out, uio_oe => uio_oe,
            bus_addr => baddr, bus_wdat => bwdat, bus_we => bwe, bus_re => bre,
            bus_take => btake, bus_rdat => brdat, host_irq => irq_o, crc_en => open
        );
end architecture;
