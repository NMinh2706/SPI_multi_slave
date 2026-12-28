library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity spi_shift_tx is
    generic (DATA_W : positive := 8);
    port (
        clk      : in  std_logic;
        rst      : in  std_logic;
        load     : in  std_logic;
        data_in  : in  std_logic_vector(DATA_W - 1 downto 0);
        shift_en : in  std_logic;
        mosi     : out std_logic
    );
end spi_shift_tx;

architecture Behavioral of spi_shift_tx is
    signal shift_reg : std_logic_vector(DATA_W - 1 downto 0) := (others => '0');
    signal mosi_reg  : std_logic := '0';
begin

    process (clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                shift_reg <= (others => '0');
                mosi_reg  <= '0';
            elsif load = '1' then
                shift_reg <= data_in;
            elsif shift_en = '1' then
                mosi_reg  <= shift_reg(DATA_W - 1);
                shift_reg <= shift_reg(DATA_W - 2 downto 0) & '0';
            end if;
        end if;
    end process;

    mosi <= mosi_reg;

end Behavioral;