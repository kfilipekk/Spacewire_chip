--top level. for now the host bus reaches the program memory and the tdc on
--ui[3], enough to prove the vhdl and delay line flow end to end.
--host map: 0x0000-0x00ff program, engine in the top two bits, 0x8000 id,
--0x8001 scratch, 0x8002 last tdc code, 0x8003 tdc hits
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
    constant TAPS : natural := 192;

    component tdc_line is
        generic (N : natural := 192);
        port (
            clk  : in  std_logic;
            din  : in  std_logic;
            snap : out std_logic_vector(N - 1 downto 0)
        );
    end component;

    signal addr          : unsigned(15 downto 0);
    signal wdat, rdat    : std_logic_vector(15 downto 0);
    signal we, re        : std_logic;
    signal miso          : std_logic;
    signal prog_sel      : std_logic;
    signal from_prog     : std_logic;
    signal bank          : natural range 0 to ENGINES - 1;
    signal praddr        : paddr_arr(0 to ENGINES - 1);
    signal prdata        : word_arr(0 to ENGINES - 1);
    signal reg_dat       : std_logic_vector(15 downto 0);
    signal scratch       : std_logic_vector(15 downto 0);
    signal snap          : std_logic_vector(TAPS - 1 downto 0);
    signal code, hits    : unsigned(15 downto 0);
    signal armed, ev     : std_logic;
    type grp_t is array (0 to 7) of unsigned(4 downto 0);
    signal grp           : grp_t;

    function ones(v : std_logic_vector) return unsigned is
        variable n : unsigned(4 downto 0) := (others => '0');
    begin
        for i in v'range loop
            if v(i) = '1' then
                n := n + 1;
            end if;
        end loop;
        return n;
    end function;
begin
    u_host : entity work.host_spi
        port map (
            clk => clk, rst_n => rst_n,
            sck => ui_in(0), mosi => ui_in(1), cs_n => ui_in(2), miso => miso,
            bus_addr => addr, bus_wdat => wdat, bus_we => we, bus_re => re,
            bus_rdat => rdat
        );

    prog_sel <= '1' when addr(15 downto 8) = x"00" else '0';

    --until the engines exist every bank reads at the host address
    praddr <= (others => addr(PCBITS - 1 downto 0));

    u_prog : entity work.prog_mem
        port map (
            clk => clk, we => we and prog_sel, waddr => addr(7 downto 0),
            wdata => wdat, pair => (others => '0'), raddr => praddr, rdata => prdata
        );

    u_tdc : tdc_line
        generic map (N => TAPS)
        port map (clk => clk, din => ui_in(3), snap => snap);

    process (clk)
    begin
        if rising_edge(clk) then
            if rst_n = '0' then
                scratch <= (others => '0');
                code    <= (others => '0');
                hits    <= (others => '0');
                armed   <= '0';
                ev      <= '0';
                from_prog <= '0';
            else
                if we = '1' and addr = x"8001" then
                    scratch <= wdat;
                end if;
                --the first snap with the edge in it is the code, counted in
                --two steps so the adders stay short
                ev <= '0';
                if unsigned(snap) = 0 then
                    armed <= '1';
                elsif armed = '1' then
                    armed <= '0';
                    ev    <= '1';
                    for k in 0 to 7 loop
                        grp(k) <= ones(snap(24 * k + 23 downto 24 * k));
                    end loop;
                end if;
                if ev = '1' then
                    code <= resize(grp(0), 16) + grp(1) + grp(2) + grp(3)
                          + grp(4) + grp(5) + grp(6) + grp(7);
                    hits <= hits + 1;
                end if;
                if re = '1' then
                    from_prog <= prog_sel;
                    bank      <= to_integer(addr(7 downto 6));
                    case to_integer(addr) is
                        when 16#8000# => reg_dat <= x"c10c";
                        when 16#8001# => reg_dat <= scratch;
                        when 16#8002# => reg_dat <= std_logic_vector(code);
                        when 16#8003# => reg_dat <= std_logic_vector(hits);
                        when others   => reg_dat <= (others => '0');
                    end case;
                end if;
            end if;
        end if;
    end process;

    rdat <= prdata(bank) when from_prog = '1' else reg_dat;

    uo_out  <= "0000000" & miso;
    uio_out <= (others => '0');
    uio_oe  <= (others => '0');
end architecture;
