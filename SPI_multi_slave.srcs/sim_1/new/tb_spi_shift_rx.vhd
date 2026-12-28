----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 11/27/2026 05:16:51 PM
-- Design Name: 
-- Module Name: tb_spi_shift_rx - Behavioral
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

entity tb_spi_shift_rx is
--  Port ( );
end tb_spi_shift_rx;

architecture Behavioral of tb_spi_shift_rx is
    signal clk      : std_logic := '0';
    signal rst      : std_logic := '1';
    signal shift_en : std_logic := '0';
    signal miso_in  : std_logic := '0';
    signal data_out : std_logic_vector(7 downto 0);
    
    constant TEST_WORD : std_logic_vector(7 downto 0) := x"A5";
begin
    clk <= not clk after 5 ns;

    dut : entity work.spi_shift_rx
        generic map (DATA_W => 8)
        port map (
            clk => clk, rst => rst, shift_en => shift_en,
            miso_in => miso_in, data_out => data_out
        );

    process
    begin
        wait for 100 ns;
        rst <= '0';
        wait for 50 ns;

        for i in 7 downto 0 loop
            wait until rising_edge(clk);
            miso_in <= TEST_WORD(i);        
            wait until rising_edge(clk);
            shift_en <= '1';                
            wait until rising_edge(clk);
            shift_en <= '0';
            wait for 30 ns;
        end loop;

        wait for 50 ns;

       
        wait;
    end process;


end Behavioral;
