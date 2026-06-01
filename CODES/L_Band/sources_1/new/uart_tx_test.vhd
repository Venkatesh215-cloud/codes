----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date:    09:51:58 05/26/2017 
-- Design Name: 
-- Module Name:    UART_SEND_INT - Behavioral 
-- Project Name: 
-- Target Devices: 
-- Tool versions: 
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
-- any Xilinx primitives in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity uart_tx_test is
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

end uart_tx_test;

architecture Behavioral of uart_tx_test is

--type fifo is array (11 downto 0) of std_logic_vector (7 downto 0);

--signal data_tx		: fifo;

signal byte_count		:	integer;
signal bit_count		:	integer;
signal reg_count		:	integer;
signal idle_count		:	integer;

signal trigger_d		:	std_logic;
signal trigger_d_d	:	std_logic;
signal clk_tx_d		:	std_logic;
signal clk_tx_d_d		:	std_logic;
signal NO_OF_BYTES	:	integer;




constant IDLE_COUNT_THR:integer:=10;

type POWER_ON_STATE_TYPE is (IDLE, ACTIVE);
type ACTIVE_STATE_TYPE is (START,DATA,STOP);


signal MAIN_STATE : POWER_ON_STATE_TYPE;
signal SUB_STATE : ACTIVE_STATE_TYPE;

begin

NO_OF_BYTES<= conv_integer(NO_OF_BYTES_TX);

process(rst,main_clk)
begin
if rst='0' then
	byte_count		<=	0;
	bit_count		<=	0;
	reg_count		<=	0;
	idle_count		<=	0;

	MAIN_STATE 		<= IDLE;
	SUB_STATE      <= START;
	uart_tx			<=	'1';
	trigger_d		<=	'0';
	trigger_d_d		<=	'0';
	uart_busy		<=	'0';
elsif rising_edge(main_clk) then

	clk_tx_d<=clk_tx;
	clk_tx_d_d<=clk_tx_d;			  
	if (clk_tx_d_d='0' and clk_tx_d='1') then
 
	case(MAIN_STATE) is 				
	when IDLE=>
		if (idle_count< IDLE_COUNT_THR) then
			idle_count		<=	idle_count+1;
		else
			idle_count		<=	0;
		end if;
		trigger_d		<=	trigger;
		trigger_d_d		<=	trigger_d;
		
		if trigger_d_d='0' and trigger_d='1' then
			MAIN_STATE<=ACTIVE;
			uart_busy<='1';
		end if;	
		
		uart_tx			<=	'1';
		byte_count		<=	0;
		bit_count		<=	0;
	when ACTIVE=>	
		case(SUB_STATE) is 		
		when START=>
					uart_tx		<=		'0';
					SUB_STATE	<=		DATA;
		when DATA=>
				if bit_count>= 0 and bit_count<=6 then
					bit_count	<=		bit_count+1;
					uart_tx		<=		data_tx(bit_count+byte_count*8);									
				elsif bit_count=7 then
					bit_count	<=	 	0;	
					uart_tx		<=		data_tx(bit_count+byte_count*8);
					SUB_STATE	<=		STOP;
				end if;
		when STOP=>
					uart_tx			<=	'1';
					SUB_STATE		<=	START;
					if (byte_count>=0 and byte_count<=(NO_OF_BYTES-2)) then 
						byte_count	<=	byte_count+1;						
					elsif byte_count=(NO_OF_BYTES-1) then
						byte_count	<=	0;
						MAIN_STATE 	<= IDLE;	
						uart_busy	<=	'0';						
					else
						byte_count	<=	0;
					end if;
		when others =>
		end case;
		
	when others =>
	end case;	
	
	end if;
 
end if;
end process;




end Behavioral;

