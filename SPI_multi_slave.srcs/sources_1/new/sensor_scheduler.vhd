library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity sensor_scheduler is
    generic (
        N_SLAVES         : positive := 2;
        CLK_FREQ_HZ      : positive := 100_000_000;
        READ_INTERVAL_MS : positive := 250
    );
    port (
        clk       : in  std_logic;
        rst       : in  std_logic;
       
        spi_start : out std_logic;
        spi_sel   : out integer range 0 to N_SLAVES - 1;
        spi_done  : in  std_logic;
        spi_rx    : in  std_logic_vector(15 downto 0);
      
        temp_all  : out std_logic_vector(N_SLAVES * 12 - 1 downto 0);
        open_all  : out std_logic_vector(N_SLAVES - 1 downto 0);
        valid     : out std_logic_vector(N_SLAVES - 1 downto 0)  
    );
end sensor_scheduler;

architecture Behavioral of sensor_scheduler is

    constant WAIT_CYCLES : positive := (CLK_FREQ_HZ / 1000) * READ_INTERVAL_MS;

    type state_t is (WAIT_INTERVAL, START_READ, WAIT_DONE);
    signal state : state_t := WAIT_INTERVAL;
    signal timer : integer range 0 to WAIT_CYCLES - 1 := 0;
    signal cur   : integer range 0 to N_SLAVES - 1 := 0;

begin

    spi_sel <= cur;

    process (clk)
    begin
        if rising_edge(clk) then
            spi_start <= '0';
            valid     <= (others => '0');

            if rst = '1' then
                state    <= WAIT_INTERVAL;
                timer    <= 0;
                cur      <= 0;
                temp_all <= (others => '0');
                open_all <= (others => '0');
            else
                case state is

                    when WAIT_INTERVAL =>
                        cur <= 0;                       
                        if timer = WAIT_CYCLES - 1 then
                            timer <= 0;
                            state <= START_READ;
                        else
                            timer <= timer + 1;
                        end if;

                    when START_READ =>
                        spi_start <= '1';
                        state     <= WAIT_DONE;

                    when WAIT_DONE =>
                        if spi_done = '1' then
                            temp_all(cur * 12 + 11 downto cur * 12) <= spi_rx(14 downto 3);
                            open_all(cur) <= spi_rx(2);
                            valid(cur)    <= '1';
                            if cur = N_SLAVES - 1 then
                                state <= WAIT_INTERVAL;   
                            else
                                cur   <= cur + 1;         
                                state <= START_READ;
                            end if;
                        end if;

                end case;
            end if;
        end if;
    end process;

end Behavioral;