library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity top is
    generic (
        N_SLAVES : positive := 2
    );
    port (
        clk      : in  std_logic;                            
        btn_rst  : in  std_logic;                              
        ja_cs_n  : out std_logic_vector(N_SLAVES - 1 downto 0);
        ja_sclk  : out std_logic;
        ja_miso  : in  std_logic
    );
end top;

architecture Behavioral of top is

    component ila_0
        port (
            clk    : in std_logic;
            probe0 : in std_logic_vector(0 downto 0);                  
            probe1 : in std_logic_vector(N_SLAVES - 1 downto 0);       
            probe2 : in std_logic_vector(0 downto 0);                  
            probe3 : in std_logic_vector(N_SLAVES * 12 - 1 downto 0);  
            probe4 : in std_logic_vector(N_SLAVES - 1 downto 0)        
        );
    end component;

    signal spi_start : std_logic;
    signal spi_sel   : integer range 0 to N_SLAVES - 1;
    signal spi_done  : std_logic;
    signal spi_rx    : std_logic_vector(15 downto 0);

    signal sclk_i    : std_logic;
    signal cs_i      : std_logic_vector(N_SLAVES - 1 downto 0);

    signal temp_all  : std_logic_vector(N_SLAVES * 12 - 1 downto 0);
    signal open_all  : std_logic_vector(N_SLAVES - 1 downto 0);
    signal valid     : std_logic_vector(N_SLAVES - 1 downto 0);

begin

    u_sched : entity work.sensor_scheduler
        generic map (N_SLAVES => N_SLAVES, READ_INTERVAL_MS => 250)
        port map (
            clk => clk, rst => btn_rst,
            spi_start => spi_start, spi_sel => spi_sel,
            spi_done => spi_done, spi_rx => spi_rx,
            temp_all => temp_all, open_all => open_all, valid => valid
        );

    u_spi : entity work.spi_master
        generic map (DATA_W => 16, N_SLAVES => N_SLAVES, DIV => 50)
        port map (
            clk => clk, rst => btn_rst,
            start => spi_start, slave_sel => spi_sel,
            cpol => '0', cpha => '0',
            tx_data => (others => '0'), rx_data => spi_rx,
            busy => open, done => spi_done,
            sclk => sclk_i, mosi => open, miso => ja_miso,
            cs_n_vec => cs_i
        );

    ja_sclk <= sclk_i;
    ja_cs_n <= cs_i;

    u_ila : ila_0
        port map (
            clk => clk,
            probe0(0) => sclk_i,
            probe1    => cs_i,
            probe2(0) => ja_miso,
            probe3    => temp_all,
            probe4    => open_all
        );

end Behavioral;