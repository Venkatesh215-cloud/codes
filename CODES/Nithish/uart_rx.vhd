----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 14.04.2026 18:42:33
-- Design Name: 
-- Module Name: uart_rx - Behavioral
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

entity uart_rx is
    generic (
        CLK_FREQ  : integer := 100_000_000;
        BAUD_RATE : integer := 115200
    );
    port (
        i_clk       : in  std_logic;
        i_rst       : in  std_logic;
        i_rx_serial : in  std_logic;
        o_rx_byte   : out std_logic_vector(7 downto 0);
        o_rx_done   : out std_logic
    );
end uart_rx;

architecture Behavioral of uart_rx is

    constant CLKS_PER_BIT : integer := CLK_FREQ / BAUD_RATE;
   
    type state_type is (S_IDLE, S_RX_START_BIT, S_RX_DATA_BITS, S_RX_STOP_BIT, S_CLEANUP);
    signal state : state_type := S_IDLE;

    signal clk_cnt : integer range 0 to CLKS_PER_BIT-1 := 0;
    signal bit_cnt : integer range 0 to 7 := 0;
    signal rx_data : std_logic_vector(7 downto 0) := (others => '0');

begin

    process(i_clk, i_rst)
    begin
        if i_rst = '1' then
            state <= S_IDLE;
            o_rx_byte <= (others => '0');
            o_rx_done <= '0';
            clk_cnt <= 0;
            bit_cnt <= 0;
            rx_data <= (others => '0');
           
        elsif rising_edge(i_clk) then
            o_rx_done <= '0'; -- Default strobe
           
            case state is
                when S_IDLE =>
                    clk_cnt <= 0;
                    bit_cnt <= 0;
                    -- Detect Start Bit (Falling Edge)
                    if i_rx_serial = '0' then
                        state <= S_RX_START_BIT;
                    else
                        state <= S_IDLE;
                    end if;
                   
                when S_RX_START_BIT =>
                    -- Wait until the middle of the start bit to sample safely
                    if clk_cnt = (CLKS_PER_BIT / 2) - 1 then
                        if i_rx_serial = '0' then
                            clk_cnt <= 0;
                            state <= S_RX_DATA_BITS;
                        else
                            state <= S_IDLE; -- glitch
                        end if;
                    else
                        clk_cnt <= clk_cnt + 1;
                    end if;
                   
                when S_RX_DATA_BITS =>
                    -- Wait a full bit period to sample the center of the next bit
                    if clk_cnt < CLKS_PER_BIT - 1 then
                        clk_cnt <= clk_cnt + 1;
                    else
                        clk_cnt <= 0;
                        rx_data(bit_cnt) <= i_rx_serial;
                       
                        if bit_cnt < 7 then
                            bit_cnt <= bit_cnt + 1;
                        else
                            bit_cnt <= 0;
                            state <= S_RX_STOP_BIT;
                        end if;
                    end if;
                   
                when S_RX_STOP_BIT =>
                    -- Wait for the stop bit period
                    if clk_cnt < CLKS_PER_BIT - 1 then
                        clk_cnt <= clk_cnt + 1;
                    else
                        o_rx_byte <= rx_data;
                        o_rx_done <= '1';
                        state <= S_CLEANUP;
                    end if;
                   
                when S_CLEANUP =>
                    state <= S_IDLE;
                   
            end case;
        end if;
    end process;

end Behavioral; 