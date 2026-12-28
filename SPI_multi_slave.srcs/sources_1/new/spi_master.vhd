library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity spi_master is
    generic (
        DATA_W   : positive := 16;   
        N_SLAVES : positive := 4;
        DIV      : positive := 50    
    );
    port (
        clk       : in  std_logic;
        rst       : in  std_logic;

        start     : in  std_logic;
        slave_sel : in  integer range 0 to N_SLAVES - 1;
        cpol      : in  std_logic;
        cpha      : in  std_logic;
        tx_data   : in  std_logic_vector(DATA_W - 1 downto 0);
        rx_data   : out std_logic_vector(DATA_W - 1 downto 0);
        busy      : out std_logic;
        done      : out std_logic;

        sclk      : out std_logic;
        mosi      : out std_logic;
        miso      : in  std_logic;
        cs_n_vec  : out std_logic_vector(N_SLAVES - 1 downto 0)
    );
end spi_master;

architecture Behavioral of spi_master is
    signal clk_en     : std_logic;
    signal lead_tick  : std_logic;
    signal trail_tick : std_logic;
    signal tx_load    : std_logic;
    signal tx_shift   : std_logic;
    signal rx_shift   : std_logic;
    signal cs_n       : std_logic;

begin

    u_clkgen : entity work.spi_clk_gen
        generic map (DIV => DIV)
        port map (
            clk        => clk,
            rst        => rst,
            enable     => clk_en,
            cpol       => cpol,
            lead_tick  => lead_tick,
            trail_tick => trail_tick,
            sclk       => sclk
        );

    u_ctrl : entity work.spi_ctrl
        generic map (DATA_W => DATA_W, SETUP_CLKS => DIV)
        port map (
            clk        => clk,
            rst        => rst,
            start      => start,
            cpha       => cpha,
            busy       => busy,
            done       => done,
            lead_tick  => lead_tick,
            trail_tick => trail_tick,
            clk_en     => clk_en,
            tx_load    => tx_load,
            tx_shift   => tx_shift,
            rx_shift   => rx_shift,
            cs_n       => cs_n
        );

    u_tx : entity work.spi_shift_tx
        generic map (DATA_W => DATA_W)
        port map (
            clk      => clk,
            rst      => rst,
            load     => tx_load,
            data_in  => tx_data,
            shift_en => tx_shift,
            mosi     => mosi
        );

    u_rx : entity work.spi_shift_rx
        generic map (DATA_W => DATA_W)
        port map (
            clk      => clk,
            rst      => rst,
            shift_en => rx_shift,
            miso_in  => miso,
            data_out => rx_data
        );

    process (cs_n, slave_sel)
    begin
        cs_n_vec            <= (others => '1');
        cs_n_vec(slave_sel) <= cs_n;
    end process;

end Behavioral;