----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 14.04.2026 18:35:00
-- Design Name: 
-- Module Name: Top_Module - Behavioral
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
Library UNISIM;
use UNISIM.vcomponents.all;


-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;
entity Top_Module is
    port (
        clk_p         : in std_logic;
        clk_n         : in std_logic;
        --i_sys_clk     : in  std_logic;
        --i_sys_rst_n   : in  std_logic; -- Active-low reset
       
        -- UART Interface to PC (Docklight)
        i_uart_rx     : in  std_logic;
        o_uart_tx     : out std_logic;
       
        -- SPI Interface to ADC
        o_adc_cs_n    : out std_logic;
        o_adc_sclk    : out std_logic;
        o_adc_sdi     : out std_logic;
        i_adc_sdo     : in  std_logic
    );
end Top_Module;

architecture Behavioral of Top_Module is

    -- Component Declarations
    component uart_rx is
        port (
            i_clk : in std_logic; 
            i_rst : in std_logic; 
            i_rx_serial : in std_logic;
            o_rx_byte : out std_logic_vector(7 downto 0); 
            o_rx_done : out std_logic
        );
    end component;

    component uart_tx is
        port (
            i_clk : in std_logic; 
            i_rst : in std_logic; 
            i_tx_start : in std_logic;
            i_tx_byte : in std_logic_vector(7 downto 0); 
            --o_tx_active : out std_logic;
            o_tx_serial : out std_logic; 
            o_tx_done : out std_logic
        );
    end component;

    component spi_interface is
        port (
            i_clk : in std_logic; 
            i_rst : in std_logic; 
            i_start_transaction : in std_logic;
            i_tx_frame : in std_logic_vector(23 downto 0); 
            o_rx_frame : out std_logic_vector(23 downto 0);
            o_transaction_done : out std_logic; 
            o_busy : out std_logic;
            o_spi_cs_n : out std_logic; 
            o_spi_sclk : out std_logic; 
            o_spi_mosi : out std_logic; 
            i_spi_miso : in std_logic
        );
    end component;

    -- Internal Signals
    signal s_rst : std_logic:='1';
    signal i_sys_clk: std_logic;
   
    signal rx_byte : std_logic_vector(7 downto 0);
    signal rx_done : std_logic;
    signal tx_byte : std_logic_vector(7 downto 0);
    signal tx_start : std_logic;
    signal tx_done : std_logic;
   
    signal spi_start : std_logic;
    signal spi_tx_frame : std_logic_vector(23 downto 0);
    signal spi_rx_frame : std_logic_vector(23 downto 0);
    signal spi_done : std_logic;
    signal spi_busy : std_logic;

    -- 8-Byte Buffer for Docklight commands
    type byte_array is array (0 to 7) of std_logic_vector(7 downto 0);
    signal cmd_buffer : byte_array := (others => x"00");
    signal buf_cnt : integer range 0 to 7 := 0;

    -- State Machine
    type state_t is (
        S_WAIT_RX, S_DECODE,
        S_WR_SPI, S_WAIT_WR_SPI,
        S_RD_SPI_F1, S_WAIT_RD_F1, S_RD_SPI_F2, S_WAIT_RD_F2,
        S_TX_REPLY, S_WAIT_TX
    );
    signal state : state_t := S_WAIT_RX;

begin
   -- s_rst <= not i_sys_rst_n;
    
       IBUFDS_inst : IBUFDS
   generic map (
      DIFF_TERM => FALSE, -- Differential Termination 
      IBUF_LOW_PWR => TRUE, -- Low power (TRUE) vs. performance (FALSE) setting for referenced I/O standards
      IOSTANDARD => "DEFAULT")
   port map (
      O => i_sys_clk,  -- Buffer output
      I => clk_p,  -- Diff_p buffer input (connect directly to top-level port)
      IB => clk_n -- Diff_n buffer input (connect directly to top-level port)
   );

    inst_uart_rx: uart_rx port map (
                                        i_clk => i_sys_clk, 
                                        i_rst => s_rst, 
                                        i_rx_serial => i_uart_rx,
                                        o_rx_byte => rx_byte, 
                                        o_rx_done => rx_done
    );

    inst_uart_tx: uart_tx port map (
                                        i_clk => i_sys_clk, 
                                        i_rst => s_rst, 
                                        i_tx_start => tx_start, 
                                        i_tx_byte => tx_byte,
                                        --o_tx_active => open, 
                                        o_tx_serial => o_uart_tx, 
                                        o_tx_done => tx_done
    );

    inst_spi: spi_interface port map (
                                        i_clk => i_sys_clk, 
                                        i_rst => s_rst, 
                                        i_start_transaction => spi_start,
                                        i_tx_frame => spi_tx_frame, 
                                        o_rx_frame => spi_rx_frame,
                                        o_transaction_done => spi_done, 
                                        o_busy => spi_busy,
                                        o_spi_cs_n => o_adc_cs_n, 
                                        o_spi_sclk => o_adc_sclk, 
                                        o_spi_mosi => o_adc_sdi, 
                                        i_spi_miso => i_adc_sdo
    );

    process(i_sys_clk, s_rst)
    begin
        if s_rst = '1' then
            state <= S_WAIT_RX;
            buf_cnt <= 0;
            spi_start <= '0';
            tx_start <= '0';
        elsif rising_edge(i_sys_clk) then
            spi_start <= '0';
            tx_start <= '0';

            case state is
                when S_WAIT_RX =>
                    if rx_done = '1' then
                        cmd_buffer(buf_cnt) <= rx_byte;
                        if buf_cnt = 7 then
                            buf_cnt <= 0;
                            state <= S_DECODE;
                        else
                            buf_cnt <= buf_cnt + 1;
                        end if;
                    end if;

                when S_DECODE =>
                    if cmd_buffer(0) = x"BB" then
                        state <= S_WR_SPI;
                    elsif cmd_buffer(0) = x"AA" then
                        state <= S_RD_SPI_F1;
                    else
                        state <= S_WAIT_RX; -- Ignore unknown command
                    end if;

                -- === REGISTER WRITE (BB) ===
                when S_WR_SPI =>
                    spi_tx_frame <= cmd_buffer(1) & cmd_buffer(2) & cmd_buffer(3);
                    spi_start <= '1';
                    state <= S_WAIT_WR_SPI;

                when S_WAIT_WR_SPI =>
                    if spi_busy = '0' and spi_done = '1' then
                        state <= S_WAIT_RX; -- Write complete, nothing to reply
                    end if;

                -- === REGISTER READ (AA) ===
                when S_RD_SPI_F1 =>
                    -- Frame 1: Send Read Command
                    spi_tx_frame <= cmd_buffer(1) & cmd_buffer(2) & cmd_buffer(3);
                    spi_start <= '1';
                    state <= S_WAIT_RD_F1;

                when S_WAIT_RD_F1 =>
                    if spi_busy = '0' and spi_done = '1' then
                        state <= S_RD_SPI_F2;
                    end if;

                when S_RD_SPI_F2 =>
                    -- Frame 2: Send NOP to clock out data
                    spi_tx_frame <= x"000000";
                    spi_start <= '1';
                    state <= S_WAIT_RD_F2;

                when S_WAIT_RD_F2 =>
                    if spi_busy = '0' and spi_done = '1' then
                        tx_byte <= spi_rx_frame(23 downto 16); -- Data is in TOP 8 bits
                        state <= S_TX_REPLY;
                    end if;

                when S_TX_REPLY =>
                    tx_start <= '1';
                    state <= S_WAIT_TX;

                when S_WAIT_TX =>
                    if tx_done = '1' then
                        state <= S_WAIT_RX;
                    end if;

            end case;
        end if;
    end process;
    
    process(i_sys_clk, s_rst)
    variable counter: integer range 0 to 1000000:=0;
    begin
    if rising_edge(i_sys_clk) then
        if counter = 1000000 then
            s_rst <= '0';
        else
            counter:=counter+1;
            s_rst <= '1';
        end if;
    end if;
    end process; 
    

end Behavioral; 