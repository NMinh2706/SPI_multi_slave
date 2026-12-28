library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_spi_master is
end tb_spi_master;

architecture sim of tb_spi_master is
    constant N : positive := 2;

    signal clk       : std_logic := '0';
    signal rst       : std_logic := '1';
    signal start     : std_logic := '0';
    signal slave_sel : integer range 0 to N - 1 := 0;
    signal tx_data   : std_logic_vector(15 downto 0) := (others => '0');
    signal rx_data   : std_logic_vector(15 downto 0);
    signal busy, done, sclk, mosi : std_logic;
    signal cs_n_vec  : std_logic_vector(N - 1 downto 0);

    signal miso      : std_logic;
    signal miso_s0   : std_logic := 'Z';
    signal miso_s1   : std_logic := 'Z';

    constant DATA_S0 : std_logic_vector(15 downto 0) := x"0320";  -- 25 do C
    constant DATA_S1 : std_logic_vector(15 downto 0) := x"0640";  -- 50 do C
begin

    clk <= not clk after 5 ns;             

    miso <= miso_s0;
    miso <= miso_s1;

    dut : entity work.spi_master
        generic map (DATA_W => 16, N_SLAVES => N, DIV => 50)   -- SCLK = 1 MHz
        port map (
            clk => clk, rst => rst, start => start, slave_sel => slave_sel,
            cpol => '0', cpha => '0',
            tx_data => tx_data, rx_data => rx_data,
            busy => busy, done => done,
            sclk => sclk, mosi => mosi, miso => miso, cs_n_vec => cs_n_vec
        );

    slave0 : process
    begin
        wait until cs_n_vec(0) = '0';
        for i in 15 downto 0 loop
            miso_s0 <= DATA_S0(i);
            if i > 0 then
                wait until falling_edge(sclk);
            end if;
        end loop;
        wait until cs_n_vec(0) = '1';
        miso_s0 <= 'Z';
    end process;

    slave1 : process
    begin
        wait until cs_n_vec(1) = '0';
        for i in 15 downto 0 loop
            miso_s1 <= DATA_S1(i);
            if i > 0 then
                wait until falling_edge(sclk);
            end if;
        end loop;
        wait until cs_n_vec(1) = '1';
        miso_s1 <= 'Z';
    end process;

    stim : process
    begin
        wait for 100 ns;
        rst <= '0';
        wait for 100 ns;

        slave_sel <= 0;
        wait for 20 ns;
        wait until rising_edge(clk);
        start <= '1';
        wait until rising_edge(clk);
        start <= '0';
        wait until done = '1';
        wait for 20 ns;
        assert rx_data = DATA_S0
            report "LOI: slave 0 doc sai" severity error;
        report "Slave 0 xong";
        wait for 1 us;

        slave_sel <= 1;
        wait for 20 ns;
        wait until rising_edge(clk);
        start <= '1';
        wait until rising_edge(clk);
        start <= '0';
        wait until done = '1';
        wait for 20 ns;
        assert rx_data = DATA_S1
            report "LOI: slave 1 doc sai" severity error;
        report "Slave 1 xong";
        wait for 1 us;

        report "HOAN TAT: " & integer'image(N) & " slave deu doc dung";
        wait;
    end process;

end sim;