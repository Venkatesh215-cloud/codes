----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 13.04.2026 16:22:00
-- Design Name: 
-- Module Name: spi_interface - Behavioral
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
use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity spi_interface is
    generic (
        CLK_FREQ_HZ : integer := 100_000_000;
        SPI_FREQ_HZ : integer := 10_000_000
    );
    port (
        i_clk               : in  std_logic;
        i_rst               : in  std_logic;
        i_start_transaction : in  std_logic;
       
        
        i_tx_frame          : in  std_logic_vector(23 downto 0);
        o_rx_frame          : out std_logic_vector(23 downto 0);
       
        o_transaction_done  : out std_logic;
        o_busy              : out std_logic;
       
        o_spi_cs_n          : out std_logic;
        o_spi_sclk          : out std_logic;
        o_spi_mosi          : out std_logic;
        i_spi_miso          : in  std_logic
    );
end spi_interface;

architecture Behavioral of spi_interface is
    constant CLKS_PER_BIT : integer := CLK_FREQ_HZ / SPI_FREQ_HZ;
    constant HALF_BIT     : integer := CLKS_PER_BIT / 2;

    type state_type is (IDLE, CS_LOW_WAIT, TRANSFER, CS_HIGH_WAIT, CS_HIGH_HOLD, DONE);
    signal state   : state_type := IDLE;
    signal clk_cnt : integer range 0 to CLKS_PER_BIT := 0;
    signal bit_cnt : integer range 0 to 24 := 0;
    signal cs_hold_cnt: integer range 0 to 20:= 0;
   
    signal tx_reg  : std_logic_vector(23 downto 0) := (others => '0');
    signal rx_reg  : std_logic_vector(23 downto 0) := (others => '0');
begin
    process(i_clk, i_rst)
    begin
        if i_rst = '1' then
            state <= IDLE;
            o_spi_cs_n <= '1';
            o_spi_sclk <= '0';
            o_spi_mosi <= '0';
            o_busy <= '0';
            o_transaction_done <= '0';
            o_rx_frame <= (others => '0');
            clk_cnt <= 0; 
            bit_cnt <= 0;
            cs_hold_cnt <= 0;
        elsif rising_edge(i_clk) then
            o_transaction_done <= '0';
            case state is
                when IDLE =>
                    o_spi_cs_n <= '1';
                    o_spi_sclk <= '0';
                    clk_cnt <= 0; 
                    bit_cnt <= 0;
                    if i_start_transaction = '1' then
                        o_busy <= '1';
                        tx_reg <= i_tx_frame;
                        state <= CS_LOW_WAIT;
                    else
                        o_busy <= '0';
                    end if;
                when CS_LOW_WAIT =>
                    o_spi_cs_n <= '0';
                    o_spi_mosi <= tx_reg(23);
                    if clk_cnt = HALF_BIT - 1 then
                        clk_cnt <= 0; 
                        state <= TRANSFER;
                    else 
                        clk_cnt <= clk_cnt + 1; 
                    end if;
                when TRANSFER =>
                    if clk_cnt = HALF_BIT - 1 then
                        o_spi_sclk <= '1';
                        rx_reg <= rx_reg(22 downto 0) & i_spi_miso;
                        clk_cnt <= clk_cnt + 1;
                    elsif clk_cnt = CLKS_PER_BIT - 1 then
                        o_spi_sclk <= '0';
                        clk_cnt <= 0; 
                        bit_cnt <= bit_cnt + 1;
                        if bit_cnt = 23 then 
                            state <= CS_HIGH_WAIT;
                        else 
                            tx_reg <= tx_reg(22 downto 0) & '0'; 
                            o_spi_mosi <= tx_reg(22); 
                        end if;
                    else 
                        clk_cnt <= clk_cnt + 1; 
                    end if;
                when CS_HIGH_WAIT =>
                    if clk_cnt = HALF_BIT - 1 then
                        o_spi_cs_n <= '1'; 
                        clk_cnt <= 0; 
                        state <= CS_HIGH_HOLD;
                    else 
                        clk_cnt <= clk_cnt + 1; 
                    end if;
                when CS_HIGH_HOLD =>
                    if cs_hold_cnt = 19 then
                        cs_hold_cnt <= 0;
                        state <= DONE;
                    else
                        cs_hold_cnt <= cs_hold_cnt + 1;
                    end if;         
                when DONE =>
                    o_rx_frame <= rx_reg;
                    o_transaction_done <= '1';
                    o_busy <= '0';
                    state <= IDLE;
            end case;
        end if;
    end process;
end Behavioral; 
