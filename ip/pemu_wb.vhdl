--wishbone b4 classic slave to the pemu register bus seam
--16 bit data, 16 bit word addresses, same map as the spi host
--writes ack one clock after the strobe, reads hold re two
--clocks for the rx tracking, sample on the third and ack next
--which mirrors the three clock fetch host_spi does
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity pemu_wb is
    port (
        clk_i    : in  std_logic;
        rst_i    : in  std_logic;
        adr_i    : in  std_logic_vector(15 downto 0);
        dat_i    : in  std_logic_vector(15 downto 0);
        dat_o    : out std_logic_vector(15 downto 0);
        we_i     : in  std_logic;
        stb_i    : in  std_logic;
        cyc_i    : in  std_logic;
        ack_o    : out std_logic;
        bus_addr : out unsigned(15 downto 0);
        bus_wdat : out std_logic_vector(15 downto 0);
        bus_we   : out std_logic;
        bus_re   : out std_logic;
        bus_take : out std_logic;
        bus_rdat : in  std_logic_vector(15 downto 0)
    );
end entity;

architecture rtl of pemu_wb is
    --fsm states, separate hold states keep ack up till stb drops
    type st_t is (s_idle, s_wrack, s_whold, s_r0, s_r1, s_r2, s_rack, s_rhold);
    signal st : st_t;
    signal rdat_q : std_logic_vector(15 downto 0);
begin
    process (clk_i)
    begin
        if rising_edge(clk_i) then
            if rst_i = '1' then
                st <= s_idle;
                ack_o <= '0';
                dat_o <= (others => '0');
                bus_addr <= (others => '0');
                bus_wdat <= (others => '0');
                bus_we <= '0';
                bus_re <= '0';
                bus_take <= '0';
                rdat_q <= (others => '0');
            else
                case st is
                    when s_idle =>
                        ack_o <= '0';
                        bus_take <= '0';
                        if cyc_i = '1' and stb_i = '1' then
                            bus_addr <= unsigned(adr_i);
                            if we_i = '1' then
                                bus_wdat <= dat_i;
                                bus_we <= '1';
                                st <= s_wrack;
                            else
                                --first of two re cycles, so rq lines up for take
                                bus_re <= '1';
                                st <= s_r0;
                            end if;
                        end if;
                    when s_wrack =>
                        bus_we <= '0';
                        ack_o <= '1';
                        st <= s_whold;
                    when s_whold =>
                        if cyc_i = '0' or stb_i = '0' then
                            ack_o <= '0';
                            st <= s_idle;
                        end if;
                    when s_r0 =>
                        --second re cycle, addr held
                        st <= s_r1;
                    when s_r1 =>
                        bus_re <= '0';
                        st <= s_r2;
                    when s_r2 =>
                        --third clock after first re, prog bank settled
                        rdat_q <= bus_rdat;
                        st <= s_rack;
                    when s_rack =>
                        dat_o <= rdat_q;
                        ack_o <= '1';
                        --core pops rx only when take meets rq, else ignored
                        bus_take <= '1';
                        st <= s_rhold;
                    when s_rhold =>
                        bus_take <= '0';
                        if cyc_i = '0' or stb_i = '0' then
                            ack_o <= '0';
                            st <= s_idle;
                        end if;
                end case;
            end if;
        end if;
    end process;
end architecture;
