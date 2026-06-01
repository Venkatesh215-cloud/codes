----------------------------------------------------------------------------------
-- Module Name: uart_tx - Behavioral
-- Description: UART Transmitter
--              8 data bits, 1 stop bit, no parity
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity uart_tx is
    Generic (
        CLK_FREQ  : integer := 100000000;  -- System clock frequency (Hz)
        BAUD_RATE : integer := 9600        -- Desired baud rate
    );
    Port (
        clk       : in  std_logic;                      -- System clock
        reset     : in  std_logic;                      -- Active high reset
        
        -- Control signals
        start     : in  std_logic;                      -- Start transmission (pulse)
        tx_data   : in  std_logic_vector(7 downto 0);   -- Data to transmit
        
        -- Status signals
        busy      : out std_logic;                      -- Transmission in progress
        done      : out std_logic;                      -- Transmission complete (1 clk pulse)
        
        -- UART interface
        uart_tx   : out std_logic                       -- UART TX line
    );
end uart_tx;

architecture Behavioral of uart_tx is

    -- Calculate baud rate divider
    constant BAUD_DIV : integer := CLK_FREQ / BAUD_RATE;  -- 100MHz/9600 = 10417
    
    -- FSM states
    type state_type is (IDLE, START_BIT, DATA_BITS, STOP_BIT);
    signal state : state_type := IDLE;
    
    -- Internal signals
    signal tx_reg       : std_logic := '1';
    signal busy_reg     : std_logic := '0';
    signal done_reg     : std_logic := '0';
    
    signal baud_counter : integer range 0 to BAUD_DIV - 1 := 0;
    signal bit_index    : integer range 0 to 7 := 0;
    signal tx_buffer    : std_logic_vector(7 downto 0) := (others => '0');
    
begin

    -- Output assignments
    uart_tx <= tx_reg;
    busy    <= busy_reg;
    done    <= done_reg;

    -- UART TX process
    process(clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                -- Reset all signals
                state        <= IDLE;
                tx_reg       <= '1';  -- UART idle is high
                busy_reg     <= '0';
                done_reg     <= '0';
                baud_counter <= 0;
                bit_index    <= 0;
                tx_buffer    <= (others => '0');
                
            else
                -- Default: done is a single pulse
                done_reg <= '0';
                
                case state is
                    
                    when IDLE =>
                        tx_reg      <= '1';      -- Keep line high
                        busy_reg    <= '0';
                        baud_counter <= 0;
                        bit_index   <= 0;
                        
                        if start = '1' then
                            tx_buffer <= tx_data;  -- Latch input data
                            busy_reg  <= '1';
                            state     <= START_BIT;
                        end if;
                    
                    when START_BIT =>
                        tx_reg <= '0';  -- Start bit is low
                        
                        if baud_counter = BAUD_DIV - 1 then
                            baud_counter <= 0;
                            state        <= DATA_BITS;
                        else
                            baud_counter <= baud_counter + 1;
                        end if;
                    
                    when DATA_BITS =>
                        tx_reg <= tx_buffer(bit_index);  -- Send LSB first
                        
                        if baud_counter = BAUD_DIV - 1 then
                            baud_counter <= 0;
                            
                            if bit_index = 7 then
                                state <= STOP_BIT;
                            else
                                bit_index <= bit_index + 1;
                            end if;
                        else
                            baud_counter <= baud_counter + 1;
                        end if;
                    
                    when STOP_BIT =>
                        tx_reg <= '1';  -- Stop bit is high
                        
                        if baud_counter = BAUD_DIV - 1 then
                            baud_counter <= 0;
                            done_reg     <= '1';  -- Signal completion
                            state        <= IDLE;
                        else
                            baud_counter <= baud_counter + 1;
                        end if;
                        
                end case;
            end if;
        end if;
    end process;

end Behavioral;