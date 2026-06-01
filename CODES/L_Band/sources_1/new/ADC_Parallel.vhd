----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 11/21/2024 11:54:12 AM
-- Design Name: 
-- Module Name: ADC_Parallel - Behavioral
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
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity ADC_Parallel is
port
(
        GLBL_Clk_i              :   in std_logic;
        UART_Clk_i              :   in std_logic;
        ADC_Clk_i               :   in std_logic;
        GLBL_Reset_b_i          :   in std_logic;				
--//					.TM_Prf_i				(w_I4_PRF_glich_free),
--//					.I3_Mon_Prt_o			(w_I6_Mon_Prt_o),
--//					.I3_Trigger_i			(w_I4_Intrpt_Adc_o),
--//					.I6_Trigger_i			(w_I4_Adc_Trig_o),
        ADC_Parallel_Trigger    :   in std_logic;
        ADC_Parallel_Trigger_time   :   in std_logic;
        A2D1_DQ_i               :   in std_logic_vector(7 downto 0);							
        A2D1_Clk_o              :   out std_logic;
        A2D1_CS_b_o             :   out std_logic;
        A2D1_SEL_o              :   out std_logic;
        A2D2_DQ_i               :   in std_logic_vector(7 downto 0);							
        A2D2_Clk_o              :   out std_logic;
        A2D2_CS_b_o             :   out std_logic;
        A2D2_SEL_o              :   out std_logic;
        ADC_Parallel_Trigger_detect_o:out std_logic;				
        SDO_Parallel_ADC_Test   :   out std_logic;
        out_of_limits_detect_parallel1   :   out std_logic;
        out_of_limits_detect_parallel2   :   out std_logic
);
end ADC_Parallel;

architecture Behavioral of ADC_Parallel is

signal ADC_Parallel_Trigger_d:std_logic;
signal ADC_Parallel_Trigger_d_d:std_logic;
signal ADC_Parallel_Trigger_time_d:std_logic;
signal ADC_Parallel_Trigger_time_d_d:std_logic;
signal ADC_Parallel_Trigger_detect:std_logic;
signal uart_busy:std_logic;
signal uart_busy_d:std_logic;
signal uart_busy_d_d:std_logic;
signal count_adc:integer;

signal uart_trigger:std_logic;
signal uart_trigger_enable:std_logic;
signal data_tx:std_logic_vector(95 downto 0);
signal NO_OF_BYTES_TX:std_logic_vector(7 downto 0);

COMPONENT uart_tx_test
port(
rst										:	in 	std_logic;
main_clk	  							:	in  std_logic;
clk_tx									:	in 	std_logic;
trigger									:	in 	std_logic;
data_tx									:	in	std_logic_vector(95 downto 0);
NO_OF_BYTES_TX 						    :	in	std_logic_vector(7 downto 0);
MSB_FIRST_LSB_FIRST_BAR_BYTE		    :	in	std_logic;
MSB_FIRST_LSB_FIRST_BAR_BIT		        :	in	std_logic;
uart_tx									:	out std_logic;
uart_busy								:   out	std_logic
);

END COMPONENT;


begin

A2D1_Clk_o<=ADC_Clk_i;
A2D2_Clk_o<=ADC_Clk_i;
A2D1_CS_b_o<='0';
A2D2_CS_b_o<='0';
A2D2_SEL_o<='1';

ADC_Parallel_Trigger_detect_o<=ADC_Parallel_Trigger_detect;

PROCESS(GLBL_Clk_i,GLBL_Reset_b_i)
BEGIN
IF GLBL_Reset_b_i='0' THEN
    ADC_Parallel_Trigger_d<='0';
    ADC_Parallel_Trigger_d_d<='0';
    ADC_Parallel_Trigger_time_d<='0';
    ADC_Parallel_Trigger_time_d_d<='0';
    uart_trigger_enable<='0';
    uart_busy_d<='0';
    uart_busy_d_d<='0';
    ADC_Parallel_Trigger_detect<='0';
    uart_trigger <=  '0';
    A2D1_SEL_o<='0'; 
    out_of_limits_detect_parallel1<='0'; 
    out_of_limits_detect_parallel2<='0'; 
    count_adc<=0;
    NO_OF_BYTES_TX<=(others=>'0');
    data_tx<=(others=>'0');
	
ELSIF RISING_EDGE(GLBL_Clk_i) THEN

uart_busy_d<=uart_busy;
uart_busy_d_d<=uart_busy_d;

ADC_Parallel_Trigger_d<=ADC_Parallel_Trigger;
ADC_Parallel_Trigger_d_d<=ADC_Parallel_Trigger_d;

ADC_Parallel_Trigger_time_d<=ADC_Parallel_Trigger_time;
ADC_Parallel_Trigger_time_d_d<=ADC_Parallel_Trigger_time_d;


    if ADC_Parallel_Trigger_detect='1' then    
        if count_adc<400 then
            NO_OF_BYTES_TX      <=  X"06";
            data_tx(7 downto 0) <=  X"14";
            data_tx(15 downto 8)<=  X"06";
            uart_trigger        <=  '0';
            A2D1_SEL_o<='0'; 
            count_adc <=  count_adc+1;       
        elsif count_adc=400 then
            data_tx(23 downto 16)<=A2D1_DQ_i;
            if (A2D1_DQ_i>=71) then
                out_of_limits_detect_parallel1<='1';
            else
                out_of_limits_detect_parallel1<='0';
            end if;
            count_adc <=  count_adc+1;
        elsif count_adc<450 then
            A2D1_SEL_o<='1';
            count_adc <=  count_adc+1;              
        elsif count_adc=450 then
            data_tx(31 downto 24)<=A2D1_DQ_i;
            data_tx(39 downto 32)<=A2D2_DQ_i; 
            if (A2D2_DQ_i>=108) then
                out_of_limits_detect_parallel2<='1';
            else
                out_of_limits_detect_parallel2<='0';
            end if;                       
            count_adc <=  count_adc+1;
        elsif count_adc<500 then
            count_adc <=  count_adc+1;  
        elsif count_adc=500 then
            data_tx(47 downto 40)   <=data_tx(7 downto 0) xor data_tx(15 downto 8) xor data_tx(23 downto 16) xor data_tx(31 downto 24) xor data_tx(39 downto 32);  
            count_adc <=  count_adc+1;
        else
            ADC_Parallel_Trigger_detect<='0';
            uart_trigger        <=  uart_trigger_enable;
            count_adc <=  0;                                     
        end if;
    else
        if uart_busy_d_d='1' and uart_busy_d='0' then
            uart_trigger        <=  '0';
        end if;
         
        if ADC_Parallel_Trigger_d_d='0' and ADC_Parallel_Trigger_d='1' then
            ADC_Parallel_Trigger_detect<='1';
            uart_trigger_enable<='1';       
        elsif ADC_Parallel_Trigger_time_d_d='0' and ADC_Parallel_Trigger_time_d='1' then
            ADC_Parallel_Trigger_detect<='1';
            uart_trigger_enable<='0'; 
        end if;        
        
    end if;        
end if;

end process;


Inst_uart_tx_test:uart_tx_test  PORT MAP
(
	rst=>(GLBL_Reset_b_i),
	main_clk=>(GLBL_Clk_i),
	clk_tx=>(UART_Clk_i),
	trigger=>(uart_trigger),
	data_tx=>(data_tx),
	NO_OF_BYTES_TX=>(NO_OF_BYTES_TX),
	MSB_FIRST_LSB_FIRST_BAR_BYTE=>('0'),
	MSB_FIRST_LSB_FIRST_BAR_BIT=>('0'),
	uart_tx=>(SDO_Parallel_ADC_Test),
	uart_busy=>(uart_busy)
);	


end Behavioral;
