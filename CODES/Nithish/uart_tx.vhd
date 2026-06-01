----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 14.04.2026 18:40:36
-- Design Name: 
-- Module Name: uart_tx - Behavioral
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

entity uart_tx is
    generic (
        CLK_FREQ  : integer := 100_000_000;
        BAUD_RATE : integer := 115200
    );
    port (
        i_clk       : in  std_logic;
        i_rst       : in  std_logic;
        i_tx_start  : in  std_logic;
        i_tx_byte   : in  std_logic_vector(7 downto 0);
       -- o_tx_active : out std_logic;
        o_tx_serial : out std_logic;
        o_tx_done   : out std_logic
    );
end uart_tx;

architecture Behavioral of uart_tx is

    constant CLKS_PER_BIT : integer := CLK_FREQ / BAUD_RATE;

    type state_type is (S_IDLE, S_TX_START_BIT, S_TX_DATA_BITS, S_TX_STOP_BIT, S_CLEANUP);
    signal state : state_type := S_IDLE;

    signal clk_cnt   : integer range 0 to CLKS_PER_BIT-1 := 0;
    signal bit_cnt   : integer range 0 to 7 := 0;
    signal tx_data   : std_logic_vector(7 downto 0) := (others => '0');

begin

    process(i_clk, i_rst)
    begin
        if i_rst = '1' then
            state <= S_IDLE;
            o_tx_serial <= '1'; -- Line idles high
--            o_tx_active <= '0';
            o_tx_done <= '0';
            clk_cnt <= 0;
            bit_cnt <= 0;
           
        elsif rising_edge(i_clk) then
            -- Default pulse
            o_tx_done <= '0';
           
            case state is
                when S_IDLE =>
                    o_tx_serial <= '1';
--                    o_tx_active <= '0';
                    clk_cnt <= 0;
                    bit_cnt <= 0;
                   
                    if i_tx_start = '1' then
                        tx_data <= i_tx_byte;
                        state <= S_TX_START_BIT;
                    end if;
                   
                when S_TX_START_BIT =>
--                    o_tx_active <= '1';
                    o_tx_serial <= '0'; -- Start bit is logic 0
                   
                    if clk_cnt < CLKS_PER_BIT-1 then
                        clk_cnt <= clk_cnt + 1;
                    else
                        clk_cnt <= 0;
                        state <= S_TX_DATA_BITS;
                    end if;
                   
                when S_TX_DATA_BITS =>
                    o_tx_serial <= tx_data(bit_cnt);
                   
                    if clk_cnt < CLKS_PER_BIT-1 then
                        clk_cnt <= clk_cnt + 1;
                    else
                        clk_cnt <= 0;
                        if bit_cnt < 7 then
                            bit_cnt <= bit_cnt + 1;
                        else
                            bit_cnt <= 0;
                            state <= S_TX_STOP_BIT;
                        end if;
                    end if;
                   
                when S_TX_STOP_BIT =>
                    o_tx_serial <= '1'; -- Stop bit is logic 1
                   
                    if clk_cnt < CLKS_PER_BIT-1 then
                        clk_cnt <= clk_cnt + 1;
                    else
                        clk_cnt <= 0;
                        o_tx_done <= '1';
                        state <= S_CLEANUP;
                    end if;
                   
                when S_CLEANUP =>
--                    o_tx_active <= '0';
                    state <= S_IDLE;
                   
            end case;
        end if;
    end process;

end Behavioral; 