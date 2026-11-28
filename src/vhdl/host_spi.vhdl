--spi target for the host, mode 0, msb first, turned into a word bus.
--a frame is cmd, addr hi, addr lo, then 16 bit words with the address
--counting up. cmd bit 7 set is a read, which has one dummy byte after the
--address so the first word can be fetched. sck is sampled on clk, so it
--has to stay under clk / 4
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity host_spi is
    port (
        clk      : in  std_logic;
        rst_n    : in  std_logic;
        sck      : in  std_logic;
        mosi     : in  std_logic;
        cs_n     : in  std_logic;
        miso     : out std_logic;
        bus_addr : out unsigned(15 downto 0);
        bus_wdat : out std_logic_vector(15 downto 0);
        bus_we   : out std_logic;
        bus_re   : out std_logic;
        bus_rdat : in  std_logic_vector(15 downto 0)
    );
end entity;

architecture rtl of host_spi is
    signal sck_s, mosi_s, cs_s : std_logic_vector(2 downto 0);
    signal bits   : unsigned(5 downto 0);  --rising edges so far in the frame
    signal sh_in  : std_logic_vector(15 downto 0);
    signal sh_out : std_logic_vector(15 downto 0);
    signal rd     : std_logic;
    signal addr   : unsigned(15 downto 0);
    signal fetch  : std_logic_vector(2 downto 0);
    signal word   : std_logic_vector(15 downto 0);
    signal we, re : std_logic;
begin
    bus_addr <= addr;
    bus_we   <= we;
    bus_re   <= re;
    miso     <= sh_out(15);

    --proved by formal/host.sby: letting go of cs drops a frame part way,
    --nothing gets written after it
    --psl default clock is rising_edge(clk);
    --psl reset_first : assume rst_n = '0';
    --psl deselect_drops_frame : assert always cs_s(1) = '1' -> next (we = '0' and bits = 0);

    process (clk)
        variable rise, fall : boolean;
        variable din : std_logic_vector(15 downto 0);
    begin
        if rising_edge(clk) then
            sck_s  <= sck_s(1 downto 0) & sck;
            mosi_s <= mosi_s(1 downto 0) & mosi;
            cs_s   <= cs_s(1 downto 0) & cs_n;
            we     <= '0';
            re     <= '0';
            fetch  <= fetch(1 downto 0) & re;
            --read data is there a couple of clocks after the strobe
            if fetch(1) = '1' then
                word <= bus_rdat;
            end if;
            --the address moves on once a write strobe has been seen
            if we = '1' then
                addr <= addr + 1;
            end if;

            rise := sck_s(2) = '0' and sck_s(1) = '1';
            fall := sck_s(2) = '1' and sck_s(1) = '0';

            if rst_n = '0' or cs_s(1) = '1' then
                bits   <= (others => '0');
                sh_out <= (others => '0');
                rd     <= '0';
            elsif rise then
                din   := sh_in(14 downto 0) & mosi_s(1);
                sh_in <= din;
                bits  <= bits + 1;
                case to_integer(bits) is
                    when 7 =>
                        rd <= din(7);
                    when 15 =>
                        addr(15 downto 8) <= unsigned(din(7 downto 0));
                    when 23 =>
                        addr(7 downto 0) <= unsigned(din(7 downto 0));
                        re <= rd;
                    when 39 =>
                        if rd = '0' then
                            bus_wdat <= din;
                            we       <= '1';
                            bits     <= to_unsigned(24, 6);
                        end if;
                    when 47 =>
                        bits <= to_unsigned(32, 6);
                    when others =>
                        null;
                end case;
            elsif fall then
                if rd = '1' and bits = 32 then
                    --a word goes out and the next one is fetched behind it
                    sh_out <= word;
                    addr   <= addr + 1;
                    re     <= '1';
                else
                    sh_out <= sh_out(14 downto 0) & '0';
                end if;
            end if;
        end if;
    end process;
end architecture;
