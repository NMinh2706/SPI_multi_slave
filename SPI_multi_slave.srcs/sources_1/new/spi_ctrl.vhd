

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity spi_ctrl is
    generic (
        DATA_W     : positive := 8;
        SETUP_CLKS : positive := 50    
    );
    port (
        clk        : in  std_logic;
        rst        : in  std_logic;

        start      : in  std_logic;
        cpha       : in  std_logic;
        busy       : out std_logic;
        done       : out std_logic;

        lead_tick  : in  std_logic;
        trail_tick : in  std_logic;

        clk_en     : out std_logic;

        tx_load    : out std_logic;
        tx_shift   : out std_logic;
        rx_shift   : out std_logic;

        cs_n       : out std_logic
    );
end spi_ctrl;

architecture Behavioral of spi_ctrl is

    type state_t is (IDLE, CS_SETUP, TRANSFER, CS_HOLD, FINISH);
    signal state : state_t := IDLE;

    signal timer    : integer range 0 to SETUP_CLKS - 1 := 0;
    signal bit_cnt  : integer range 0 to DATA_W - 1 := 0;
    signal cs_n_reg : std_logic := '1';

    signal sample_tick : std_logic;   
    signal shift_tick  : std_logic;   
    signal preload     : std_logic;   

begin
    sample_tick <= lead_tick  when cpha = '0' else trail_tick;
    shift_tick  <= trail_tick when cpha = '0' else lead_tick;

    preload <= '1' when (state = CS_SETUP and cpha = '0' and timer = SETUP_CLKS - 1)
               else '0';

    busy     <= '0' when state = IDLE else '1';
    done     <= '1' when state = FINISH else '0';
    clk_en   <= '1' when state = TRANSFER else '0';
    tx_load  <= '1' when (state = IDLE and start = '1') else '0';
    rx_shift <= sample_tick when state = TRANSFER else '0';
    tx_shift <= shift_tick  when state = TRANSFER else preload;

    cs_n <= cs_n_reg;

    process (clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                state    <= IDLE;
                cs_n_reg <= '1';
                timer    <= 0;
                bit_cnt  <= 0;
            else
                case state is

                    when IDLE =>
                        if start = '1' then
                            cs_n_reg <= '0';       
                            timer    <= 0;
                            bit_cnt  <= 0;
                            state    <= CS_SETUP;
                        end if;

                    when CS_SETUP =>
                        if timer = SETUP_CLKS - 1 then
                            timer <= 0;
                            state <= TRANSFER;
                        else
                            timer <= timer + 1;
                        end if;

                    when TRANSFER =>
                        if trail_tick = '1' then          
                            if bit_cnt = DATA_W - 1 then  
                                state <= CS_HOLD;
                            else
                                bit_cnt <= bit_cnt + 1;
                            end if;
                        end if;

                    when CS_HOLD =>
                        if timer = SETUP_CLKS - 1 then
                            timer    <= 0;
                            cs_n_reg <= '1';          
                            state    <= FINISH;
                        else
                            timer <= timer + 1;
                        end if;

                    when FINISH =>
                        state <= IDLE;

                end case;
            end if;
        end if;
    end process;

end Behavioral;
