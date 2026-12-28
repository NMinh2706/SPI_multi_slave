----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 11/27/2026 03:54:10 PM
-- Design Name: 
-- Module Name: tb_spi_clk_gen - Behavioral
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

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity tb_spi_clk_gen is
--  Port ( );
end tb_spi_clk_gen;

architecture Behavioral of tb_spi_clk_gen is
    signal clk    : std_logic := '0';
    signal rst    : std_logic := '1';
    signal enable : std_logic := '0';
    signal cpol   : std_logic := '0';
    signal sclk   : std_logic;
    signal lead_tick  : std_logic;
    signal trail_tick : std_logic;
    
begin
    clk <= not clk after 5 ns;
    
    DUT: entity work.spi_clk_gen
            generic map (DIV => 5)
            port map (
                clk => clk, rst => rst, enable => enable, cpol => cpol,
                sclk => sclk, lead_tick => lead_tick, trail_tick => trail_tick
            );
    process
    begin
        wait for 50 ns;
        
        rst <= '0';
        wait for 20 ns;
        
        cpol <= '0';
        enable <= '1';
        wait for 500 ns;
        enable <= '0';
        wait for 100 ns;
        
        cpol <= '1';
        enable <= '0';
        wait for 100 ns;
        enable <= '1';
        wait for 500 ns;
        enable <= '0';
        wait for 100 ns;
        
        wait;
        
    end process;

end Behavioral;
