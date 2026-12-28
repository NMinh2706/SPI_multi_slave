


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity spi_shift_rx is
    generic (DATA_W : positive := 8);
    
    Port ( clk : in STD_LOGIC;
           rst : in STD_LOGIC;
           shift_en : in STD_LOGIC;
           miso_in : in STD_LOGIC;
           data_out : out STD_LOGIC_VECTOR(DATA_W-1 downto 0));
end spi_shift_rx;

architecture Behavioral of spi_shift_rx is
    signal shift_reg : std_logic_vector(DATA_W - 1 downto 0) := (others => '0');
begin
    process (clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                shift_reg <= (others => '0');
            elsif shift_en = '1' then
               shift_reg <= shift_reg(DATA_W - 2 downto 0) & miso_in;
            end if;
        end if;
    end process;

   data_out <= shift_reg;


end Behavioral;
