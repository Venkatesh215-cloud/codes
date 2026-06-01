----------------------------------------------------------------------------------
-- Module Name: spi_master - Behavioral
-- Description: Simple SPI Master - Mode 0 (CPOL=0, CPHA=0)
--              Sends 8 bits of data and receives 8 bits
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity spi_master is
    Generic (
        CLK_DIV : integer := 50  -- SPI clock divider (100MHz/50/2 = 1MHz SPI clock)
    );
    Port (
        clk         : in  std_logic;                      -- System clock
        reset       : in  std_logic;                      -- Active high reset
        
        -- Control signals
        start       : in  std_logic;                      -- Start transmission (pulse)
        tx_data     : in  std_logic_vector(7 downto 0);   -- Data to transmit
        
        -- Status signals
        busy        : out std_logic;                      -- SPI transaction in progress
        done        : out std_logic;                      -- Transaction complete (1 clk pulse)
        rx_data     : out std_logic_vector(7 downto 0);   -- Received data
        
        -- SPI interface
        spi_cs      : out std_logic;                      -- Chip select (active low)
        spi_sclk    : out std_logic;                      -- SPI clock
        spi_mosi    : out std_logic;                      -- Master Out Slave In
        spi_miso    : in  std_logic                       -- Master In Slave Out
    );
end spi_master;

architecture Behavioral of spi_master is
    
    -- Internal signals
    signal sclk_reg     : std_logic := '0';
    signal cs_reg       : std_logic := '1';
    signal mosi_reg     : std_logic := '0';
    signal busy_reg     : std_logic := '0';
    signal done_reg     : std_logic := '0';
    
    signal clk_counter  : integer range 0 to CLK_DIV - 1 := 0;
    signal bit_index    : integer range 0 to 7 := 7;
    
    signal tx_buffer    : std_logic_vector(7 downto 0) := (others => '0');
    signal rx_buffer    : std_logic_vector(7 downto 0) := (others => '0');
    
begin

    -- Output assignments
    spi_cs   <= cs_reg;
    spi_sclk <= sclk_reg;
    spi_mosi <= mosi_reg;
    busy     <= busy_reg;
    done     <= done_reg;
    rx_data  <= rx_buffer;

    -- Main SPI process
    process(clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                -- Reset all signals
                sclk_reg    <= '0';
                cs_reg      <= '1';
                mosi_reg    <= '0';
                busy_reg    <= '0';
                done_reg    <= '0';
                clk_counter <= 0;
                bit_index   <= 7;
                tx_buffer   <= (others => '0');
                rx_buffer   <= (others => '0');
                
            else
                -- Default: done is a single pulse
                done_reg <= '0';
                
                if busy_reg = '0' then
                    -- Idle state: wait for start signal
                    if start = '1' then
                        busy_reg    <= '1';
                        cs_reg      <= '0';          -- Assert chip select
                        sclk_reg    <= '0';          -- Clock starts low (Mode 0)
                        clk_counter <= 0;
                        bit_index   <= 7;
                        tx_buffer   <= tx_data;      -- Latch input data
                        mosi_reg    <= tx_data(7);   -- Output MSB first
                    end if;
                    
                else
                    -- Transaction in progress
                    if clk_counter = CLK_DIV - 1 then
                        clk_counter <= 0;
                        sclk_reg    <= not sclk_reg;  -- Toggle SPI clock
                        
                        if sclk_reg = '0' then
                            -- Rising edge of SCLK: slave reads MOSI
                            -- Just hold the data stable (already set)
                            
                        else
                            -- Falling edge of SCLK: master reads MISO
                            rx_buffer(bit_index) <= spi_miso;
                            
                            if bit_index = 0 then
                                -- Last bit received
                                busy_reg <= '0';
                                done_reg <= '1';
                                cs_reg   <= '1';    -- De-assert chip select
                            else
                                -- Prepare next bit
                                bit_index <= bit_index - 1;
                                mosi_reg  <= tx_buffer(bit_index - 1);
                            end if;
                        end if;
                        
                    else
                        clk_counter <= clk_counter + 1;
                    end if;
                end if;
            end if;
        end if;
    end process;

end Behavioral;