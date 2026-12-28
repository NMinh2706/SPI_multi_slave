----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 11/29/2026 04:45:53 PM
-- Design Name: 
-- Module Name: tb_spi_ctrl - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- 
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_spi_ctrl is
end tb_spi_ctrl;

architecture sim of tb_spi_ctrl is
    signal clk        : std_logic := '0';
    signal rst        : std_logic := '1';
    signal start      : std_logic := '0';
    signal cpol       : std_logic := '0';
    signal cpha       : std_logic := '0';
    signal busy       : std_logic;
    signal done       : std_logic;
    signal lead_tick  : std_logic;
    signal trail_tick : std_logic;
    signal clk_en     : std_logic;
    signal sclk       : std_logic;
    signal tx_load    : std_logic;
    signal tx_shift   : std_logic;
    signal rx_shift   : std_logic;
    signal cs_n       : std_logic;
begin

    clk <= not clk after 5 ns;

    u_clkgen : entity work.spi_clk_gen
        generic map (DIV => 5)
        port map (
            clk => clk, rst => rst, enable => clk_en, cpol => cpol,
            lead_tick => lead_tick, trail_tick => trail_tick, sclk => sclk
        );

    u_ctrl : entity work.spi_ctrl
        generic map (DATA_W => 8, SETUP_CLKS => 5)
        port map (
            clk => clk, rst => rst, start => start, cpha => cpha,
            busy => busy, done => done,
            lead_tick => lead_tick, trail_tick => trail_tick,
            clk_en => clk_en,
            tx_load => tx_load, tx_shift => tx_shift, rx_shift => rx_shift,
            cs_n => cs_n
        );

    process
    begin
        wait for 100 ns;
        rst <= '0';
        wait for 100 ns;

        -- L?n 1: CPHA = 0 (mode 0)
        cpha <= '0';
        wait until rising_edge(clk);
        start <= '1';
        wait until rising_edge(clk);
        start <= '0';
        wait until done = '1';
        wait for 200 ns;

        -- L?n 2: CPHA = 1 (mode 1)
        cpha <= '1';
        wait until rising_edge(clk);
        start <= '1';
        wait until rising_edge(clk);
        start <= '0';
        wait until done = '1';
        wait for 200 ns;

        wait;
    end process;

end sim;