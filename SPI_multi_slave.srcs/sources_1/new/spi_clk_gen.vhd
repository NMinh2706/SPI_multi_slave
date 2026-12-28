

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity spi_clk_gen is
    generic(DIV : positive := 50);
    
    Port ( clk : in STD_LOGIC;
           rst : in STD_LOGIC;
           enable : in STD_LOGIC;
           cpol : in  std_logic;
           lead_tick  : out std_logic;
           trail_tick : out std_logic; 
           sclk : out STD_LOGIC);
end spi_clk_gen;

architecture Behavioral of spi_clk_gen is
    signal counter : integer range 0 to DIV-1 := 0;
    signal sclk_reg : std_logic := '0';
    signal active     : std_logic := '0';    
    signal lead_reg   : std_logic := '0';
    signal trail_reg  : std_logic := '0';
begin
    process(clk)
    begin
        if rising_edge(clk) then
            lead_reg  <= '0';
            trail_reg <= '0';
        
            if rst = '1' or enable = '0'  then
                counter <= 0;
                active   <= '0';
                sclk_reg <= cpol;
            else
                if counter = DIV - 1 then
                    counter <= 0;
                    sclk_reg <= not sclk_reg;
                    active <= not active;   
                    if active = '0' then
                        lead_reg  <= '1';
                    else
                        trail_reg <= '1';
                    end if;
                else
                    counter <= counter + 1;
                end if;
            end if;
        end if;
    end process;
    
    sclk       <= sclk_reg;
    lead_tick  <= lead_reg;
    trail_tick <= trail_reg;

end Behavioral;
