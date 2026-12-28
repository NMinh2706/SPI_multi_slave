----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 11/27/2026 04:53:55 PM
-- Design Name: 
-- Module Name: tb_spi_shift_tx - Behavioral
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

entity tb_spi_shift_tx is
--  Port ( );
end tb_spi_shift_tx;

architecture Behavioral of tb_spi_shift_tx is
    signal clk      : std_logic := '0';
    signal rst      : std_logic := '1';
    signal load     : std_logic := '0';
    signal data_in  : std_logic_vector(7 downto 0) := (others => '0');
    signal shift_en : std_logic := '0';
    signal mosi     : std_logic;
begin
    clk <= not clk after 5 ns;

    dut : entity work.spi_shift_tx
        generic map (DATA_W => 8)
        port map (
            clk => clk, rst => rst, load => load,
            data_in => data_in, shift_en => shift_en, mosi => mosi
        );

    process
    begin
        wait for 100 ns;
        rst <= '0';
        wait for 50 ns;

        -- N?p 0xA5 = 1010 0101
        wait until rising_edge(clk);
        data_in <= x"A5";
        load    <= '1';
        wait until rising_edge(clk);
        load    <= '0';
        wait for 30 ns;

        for i in 1 to 8 loop
            wait until rising_edge(clk);
            shift_en <= '1';
            wait until rising_edge(clk);
            shift_en <= '0';
            wait for 50 ns;
        end loop;
        
        rst <= '1';
        wait for 100 ns;
        wait;
    end process;


end Behavioral;
