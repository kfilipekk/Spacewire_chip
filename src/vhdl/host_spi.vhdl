--spi target for the host, mode 0, msb first, turned into a word bus.
--a frame is cmd, addr hi, addr lo, then 16 bit words with the address
--counting up. cmd bit 7 set is a read, which has one dummy byte after the
--address so the first word can be fetched. cmd bit 6 holds the address,
--bit 5 instead flips its bit 0 each word, lo and hi of a 32 bit register,
--so a fifo streams in one frame. sck is sampled on clk, so it has to stay
--under clk / 4, and a read's miso moves up to 3 clocks after sck falls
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
        crc_en   : in  std_logic := '0';  --optional ecss 0x07 crc-8 on write frames
        crc_bad  : out std_logic;         --1 clock pulse when a write word fails crc
        bus_addr : out unsigned(15 downto 0);
        bus_wdat : out std_logic_vector(15 downto 0);
        bus_we   : out std_logic;
        bus_re   : out std_logic;
        bus_take : out std_logic;  --the host clocked the first bit of a word read
        bus_rdat : in  std_logic_vector(15 downto 0)
    );
end entity;

architecture rtl of host_spi is
    signal sck_s, mosi_s, cs_s : std_logic_vector(2 downto 0);
    signal bits   : unsigned(5 downto 0);  --rising edges so far in the frame
    signal sh_in  : std_logic_vector(15 downto 0);
    signal sh_out : std_logic_vector(15 downto 0);
    signal rd     : std_logic;
    signal md     : std_logic_vector(1 downto 0);  --hold, flip bit 0
    signal addr   : unsigned(15 downto 0);
    signal fetch  : std_logic_vector(2 downto 0);
    signal word   : std_logic_vector(15 downto 0);
    signal we, re : std_logic;
    signal take   : std_logic;
    signal crc    : std_logic_vector(7 downto 0);  --running ecss 0x07 crc-8
    signal cbad   : std_logic;
    signal nxt    : unsigned(15 downto 0);

    function step(a : unsigned(15 downto 0); m : std_logic_vector(1 downto 0)) return unsigned is
    begin
        if m(0) = '1' then
            return a(15 downto 1) & not a(0);
        elsif m(1) = '1' then
            return a;
        end if;
        return a + 1;
    end function;

    function crc8_bit(c : std_logic_vector(7 downto 0); b : std_logic) return std_logic_vector is
        variable s : std_logic_vector(7 downto 0);
    begin
        s := c(6 downto 0) & '0';
        if (c(7) xor b) = '1' then
            s := s xor x"07";
        end if;
        return s;
    end function;
begin
    bus_addr <= addr;
    bus_we   <= we;
    bus_re   <= re;
    bus_take <= take;
    crc_bad  <= cbad;
    nxt      <= step(addr, md);
    miso     <= sh_out(15);

    --proved by formal/host.sby: letting go of cs drops a frame part way,
    --nothing gets written after it, and bad crc-8 blocks writes
    --psl default clock is rising_edge(clk);
    --psl reset_first : assume rst_n = '0';
    --psl deselect_drops_frame : assert always cs_s(1) = '1' -> next (we = '0' and bits = 0);
    --psl crc_bad_blocks_write : assert always (rst_n = '1' and cs_s(1) = '0' and sck_s(2) = '0' and sck_s(1) = '1' and rd = '0' and crc_en = '1' and bits = 47 and crc8_bit(crc, mosi_s(1)) /= x"00") -> next (we = '0' and cbad = '1');
    --psl crc_good_commits_write : assert always (rst_n = '1' and cs_s(1) = '0' and sck_s(2) = '0' and sck_s(1) = '1' and rd = '0' and crc_en = '1' and bits = 47 and crc8_bit(crc, mosi_s(1)) = x"00") -> next (we = '1' and cbad = '0');

    process (clk)
        variable rise, fall : boolean;
        variable din  : std_logic_vector(15 downto 0);
        variable cnxt : std_logic_vector(7 downto 0);
    begin
        if rising_edge(clk) then
            sck_s  <= sck_s(1 downto 0) & sck;
            mosi_s <= mosi_s(1 downto 0) & mosi;
            cs_s   <= cs_s(1 downto 0) & cs_n;
            we     <= '0';
            re     <= '0';
            take   <= '0';
            cbad   <= '0';
            fetch  <= fetch(1 downto 0) & re;
            --read data is there a couple of clocks after the strobe
            if fetch(1) = '1' then
                word <= bus_rdat;
            end if;
            --the address moves on once a write strobe has been seen
            if we = '1' then
                addr <= nxt;
            end if;

            rise := sck_s(2) = '0' and sck_s(1) = '1';
            fall := sck_s(2) = '1' and sck_s(1) = '0';

            if rst_n = '0' or cs_s(1) = '1' then
                bits   <= (others => '0');
                sh_out <= (others => '0');
                rd     <= '0';
                crc    <= (others => '0');
            elsif rise then
                din   := sh_in(14 downto 0) & mosi_s(1);
                cnxt  := crc8_bit(crc, mosi_s(1));
                sh_in <= din;
                crc   <= cnxt;
                bits  <= bits + 1;
                case to_integer(bits) is
                    when 7 =>
                        rd <= din(7);
                        md <= din(6 downto 5);
                    when 15 =>
                        addr(15 downto 8) <= unsigned(din(7 downto 0));
                    when 23 =>
                        addr(7 downto 0) <= unsigned(din(7 downto 0));
                        re <= rd;
                    when 39 =>
                        if rd = '0' then
                            bus_wdat <= din;
                            if crc_en = '0' then
                                we   <= '1';
                                bits <= to_unsigned(24, 6);
                                crc  <= (others => '0');
                            end if;
                        end if;
                    when 32 =>
                        take <= rd;
                    when 47 =>
                        if rd = '1' then
                            bits <= to_unsigned(32, 6);
                        else
                            if cnxt = x"00" then
                                we <= '1';
                            else
                                cbad <= '1';
                            end if;
                            crc  <= (others => '0');
                            bits <= to_unsigned(24, 6);
                        end if;
                    when others =>
                        null;
                end case;
            elsif fall then
                if rd = '1' and bits = 32 then
                    --a word goes out and the next one is fetched behind it
                    sh_out <= word;
                    addr   <= nxt;
                    re     <= '1';
                else
                    sh_out <= sh_out(14 downto 0) & '0';
                end if;
            end if;
        end if;
    end process;
end architecture;
