----------------------------------------------------------------------------------
-- Module Name: Top_Module - Behavioral
-- WITH INTERNAL LOOPBACK SUPPORT
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Top_Module is
    Port (
        clk100      : in  std_logic;
        reset       : in  std_logic;
        
        -- SPI interface
        spi_cs      : out std_logic;
        spi_sclk    : out std_logic;
        spi_mosi    : out std_logic;    -- Stays as 'out'
        spi_miso    : in  std_logic;
        
        -- UART interface
        uart_tx     : out std_logic
    );
end Top_Module;

architecture Behavioral of Top_Module is

    constant SYS_CLK_FREQ       : integer := 100000000;
    constant TIMER_MAX_COUNT    : integer := 99999999;
    constant SPI_CLK_DIVIDER    : integer := 50;
    constant SPI_DATA_TO_SEND   : std_logic_vector(7 downto 0) := X"A5";
    constant UART_BAUD_RATE     : integer := 9600;
    
    signal one_sec_counter      : integer range 0 to TIMER_MAX_COUNT := 0;
    signal one_sec_pulse        : std_logic := '0';
    
    signal spi_start_transfer   : std_logic := '0';
    signal spi_data_out         : std_logic_vector(7 downto 0) := SPI_DATA_TO_SEND;
    signal spi_data_in          : std_logic_vector(7 downto 0);
    signal spi_transfer_active  : std_logic;
    signal spi_transfer_done    : std_logic;
    
    signal uart_start_tx        : std_logic := '0';
    signal uart_data_out        : std_logic_vector(7 downto 0) := (others => '0');
    signal uart_tx_active       : std_logic;
    signal uart_tx_complete     : std_logic;
    
    -- ? INTERNAL SIGNALS for SPI (can be read)
    signal spi_mosi_internal    : std_logic;
    signal spi_miso_internal    : std_logic;
    signal spi_cs_internal      : std_logic;
    signal spi_sclk_internal    : std_logic;

begin

    -- ========================================
    -- ? Connect internal signals to output ports
    -- ========================================
    spi_mosi <= spi_mosi_internal;
    spi_cs   <= spi_cs_internal;
    spi_sclk <= spi_sclk_internal;
    
    -- ========================================
    -- ? LOOPBACK MODE (for testing without external device)
    -- Comment out this line when connecting real SPI slave
    -- ========================================
    spi_miso_internal <= spi_mosi_internal;  -- ? Now we can read internal signal
    
    -- ========================================
    -- For external SPI device, use this instead:
    -- spi_miso_internal <= spi_miso;
    -- ========================================

    -- ========================================
    -- 1-Second Timer
    -- ========================================
    timer_process: process(clk100)
    begin
        if rising_edge(clk100) then
            if reset = '1' then
                one_sec_counter <= 0;
                one_sec_pulse   <= '0';
            else
                if one_sec_counter = TIMER_MAX_COUNT then
                    one_sec_counter <= 0;
                    one_sec_pulse   <= '1';
                else
                    one_sec_counter <= one_sec_counter + 1;
                    one_sec_pulse   <= '0';
                end if;
            end if;
        end if;
    end process timer_process;

    -- ========================================
    -- Control Logic
    -- ========================================
    control_process: process(clk100)
    begin
        if rising_edge(clk100) then
            if reset = '1' then
                spi_start_transfer  <= '0';
                uart_start_tx       <= '0';
                uart_data_out       <= (others => '0');
            else
                spi_start_transfer  <= '0';
                uart_start_tx       <= '0';
                
                if one_sec_pulse = '1' then
                    spi_start_transfer <= '1';
                end if;
                
                if spi_transfer_done = '1' then
                    uart_data_out <= spi_data_in;
                    uart_start_tx <= '1';
                end if;
            end if;
        end if;
    end process control_process;

    -- ========================================
    -- SPI Master Instance
    -- ========================================
    spi_master_inst: entity work.spi_master
        generic map (
            CLK_DIV => SPI_CLK_DIVIDER
        )
        port map (
            clk         => clk100,
            reset       => reset,
            start       => spi_start_transfer,
            tx_data     => spi_data_out,
            busy        => spi_transfer_active,
            done        => spi_transfer_done,
            rx_data     => spi_data_in,
            spi_cs      => spi_cs_internal,      -- ? Use internal signals
            spi_sclk    => spi_sclk_internal,    -- ? Use internal signals
            spi_mosi    => spi_mosi_internal,    -- ? Use internal signals
            spi_miso    => spi_miso_internal     -- ? Use internal signals
        );
    
    -- ========================================
    -- UART Transmitter Instance
    -- ========================================
    uart_transmitter_inst: entity work.uart_tx
        generic map (
            CLK_FREQ  => SYS_CLK_FREQ,
            BAUD_RATE => UART_BAUD_RATE
        )
        port map (
            clk       => clk100,
            reset     => reset,
            start     => uart_start_tx,
            tx_data   => uart_data_out,
            busy      => uart_tx_active,
            done      => uart_tx_complete,
            uart_tx   => uart_tx
        );

end Behavioral;