--tiny check of pemu_wb against a behavioural register file
--does one write then one read, checks the word comes back
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_pemu_wb is
end entity;

architecture sim of tb_pemu_wb is
    signal clk : std_logic := '0';
    signal rst : std_logic := '1';
    signal adr, dat_i, dat_o : std_logic_vector(15 downto 0) := (others => '0');
    signal we, stb, cyc, ack : std_logic := '0';
    signal baddr : unsigned(15 downto 0);
    signal bwdat, brdat : std_logic_vector(15 downto 0);
    signal bwe, bre, btake : std_logic;
    --behavioural file with core timing, data valid before third clock
    type mem_t is array (0 to 255) of std_logic_vector(15 downto 0);
    signal mem : mem_t := (others => (others => '0'));
    signal a1 : unsigned(7 downto 0) := (others => '0');
begin
    clk <= not clk after 8.333 ns;

    u_dut : entity work.pemu_wb
        port map (
            clk_i => clk, rst_i => rst,
            adr_i => adr, dat_i => dat_i, dat_o => dat_o,
            we_i => we, stb_i => stb, cyc_i => cyc, ack_o => ack,
            bus_addr => baddr, bus_wdat => bwdat, bus_we => bwe,
            bus_re => bre, bus_take => btake, bus_rdat => brdat
        );

    --mimic the seam: writes land at once, reads latched next edge
    brdat <= mem(to_integer(a1));
    process (clk)
    begin
        if rising_edge(clk) then
            if bwe = '1' then
                mem(to_integer(baddr(7 downto 0))) <= bwdat;
            end if;
            if bre = '1' then
                a1 <= baddr(7 downto 0);
            end if;
        end if;
    end process;

    process
        --one wishbone write, ack in one clock
        procedure wb_write(a : std_logic_vector(15 downto 0); d : std_logic_vector(15 downto 0)) is
        begin
            adr <= a; dat_i <= d; we <= '1'; stb <= '1'; cyc <= '1';
            wait until rising_edge(clk);
            wait until rising_edge(clk);
            wait until ack = '1';
            wait until rising_edge(clk);
            stb <= '0'; cyc <= '0'; we <= '0';
            wait until rising_edge(clk);
        end procedure;
        --one wishbone read, ack after the seam latency
        procedure wb_read(a : std_logic_vector(15 downto 0); d : out std_logic_vector(15 downto 0)) is
        begin
            adr <= a; we <= '0'; stb <= '1'; cyc <= '1';
            wait until rising_edge(clk);
            wait until ack = '1';
            d := dat_o;
            wait until rising_edge(clk);
            stb <= '0'; cyc <= '0';
            wait until rising_edge(clk);
        end procedure;
        variable got : std_logic_vector(15 downto 0);
    begin
        wait for 40 ns;
        rst <= '0';
        wait until rising_edge(clk);
        wb_write(x"8001", x"1234");
        wb_read(x"8001", got);
        --read back what was written
        assert got = x"1234" report "bad readback" severity failure;
        wb_write(x"0002", x"abcd");
        wb_read(x"0002", got);
        assert got = x"abcd" report "bad readback" severity failure;
        report "tb_pemu_wb ok" severity note;
        std.env.stop;
        wait;
    end process;
end architecture;
