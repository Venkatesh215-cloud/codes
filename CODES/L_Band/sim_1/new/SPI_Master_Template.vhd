----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date:    09:17:49 10/29/2020 
-- Design Name: 
-- Module Name:    SPI_Master_Template - Behavioral 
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

entity SPI_Master_Template is
	generic 
			(
			SPI_CS_ACTIVE_STATE	:STD_LOGIC:= '0';
			CPOL						:STD_LOGIC:= '0';
			CPHA						:STD_LOGIC:= '0'
			);
    Port ( 
				RESET 									: IN std_logic;
				MAIN_CLK 								: IN std_logic;
				SPI_CLK 									: IN std_logic;
				SPI_CLK_offset 						: IN std_logic;
				SPI_Trigger 							: IN std_logic;
				SPI_R_W_BAR 							: IN std_logic;
				SPI_data_tx 							: IN std_logic_vector(99 downto 0);
				SPI_data_rx 							: OUT std_logic_vector(99 downto 0);
				SPI_NO_OF_BITS_TX 					: IN std_logic_vector(7 downto 0);
				SPI_NO_OF_BITS_RX 					: IN std_logic_vector(7 downto 0);
				SPI_MSB_FIRST_LSB_FIRST_BAR_BIT 	: IN std_logic;
				SPI_MISO 								: IN std_logic;          
				SPI_SCLK 								: OUT std_logic;
				SPI_MOSI 								: OUT std_logic;
				SPI_CS 									: OUT std_logic;
				SPI_LE 									: OUT std_logic;
				SPI_BUSY 								: OUT std_logic
			 );
end SPI_Master_Template;

architecture Behavioral of SPI_Master_Template is

signal bit_count_track_tx	:	integer;
signal bit_count_tx			:	integer;
signal bit_count_track_rx	:	integer;
signal bit_count_rx			:	integer;



signal idle_count				:	integer;

signal SPI_Trigger_d			:	std_logic;
signal SPI_Trigger_d_d		:	std_logic;
signal SPI_CLK_d				:	std_logic;
signal SPI_CLK_d_d			:	std_logic;
signal spi_clk_offset_d		:	std_logic;
signal spi_clk_offset_d_d	:	std_logic;
signal spi_latch_int			:	std_logic;
signal CLK_EDGE				:	std_logic;
signal SPI_NO_OF_BITS_TX_INT 		:	integer;
signal SPI_NO_OF_BITS_RX_INT 		:	integer;
signal LE_Count				 		:	integer;


constant IDLE_COUNT_THR:integer:=10;
constant LE_COUNT_THR:integer:=2;

type POWER_ON_STATE_TYPE is (IDLE, ACTIVE);
type ACTIVE_STATE_TYPE is (WRITE_STATE,READ_STATE,LE_STATE);


signal MAIN_STATE : POWER_ON_STATE_TYPE;
signal SUB_STATE : ACTIVE_STATE_TYPE;



begin


SPI_NO_OF_BITS_TX_INT<= conv_integer(SPI_NO_OF_BITS_TX);
SPI_NO_OF_BITS_RX_INT<= conv_integer(SPI_NO_OF_BITS_RX);

process(main_clk,RESET)
begin
if RESET='0' then
	bit_count_track_tx	<= 0;
	bit_count_tx			<=	0;
	bit_count_track_rx	<= 0;
	bit_count_rx			<=	0;	
	idle_count				<=	0;
	LE_Count					<=	0;
	SPI_BUSY					<= '0';

	MAIN_STATE 				<= IDLE;
	SUB_STATE				<=	WRITE_STATE;
	SPI_MOSI					<=	'0';
	SPI_Trigger_d			<=	'0';
	SPI_Trigger_d_d		<=	'0';
	SPI_CS					<=	not(SPI_CS_ACTIVE_STATE);
	SPI_LE					<=	'0';
	spi_latch_int			<=	'0';
	SPI_LE					<= '0';
	CLK_EDGE					<= CPOL;
	
	SPI_CLK_d				<=	'0';
	SPI_CLK_d_d				<=	'0';			
	SPI_CLK_offset_d		<=	'0';			
	SPI_CLK_offset_d_d	<=	'0';		
	
elsif rising_edge(main_clk) then

	SPI_CLK_d<=SPI_CLK;
	SPI_CLK_d_d<=SPI_CLK_d;			
	SPI_CLK_offset_d<=SPI_CLK_offset;			
	SPI_CLK_offset_d_d<=SPI_CLK_offset_d;			


	
	if (SPI_CLK_d_d=CLK_EDGE and SPI_CLK_d=not(CLK_EDGE)) then
 
		case(MAIN_STATE) is 				
		when IDLE=>
			if (idle_count< IDLE_COUNT_THR) then
				idle_count		<=	idle_count+1;
			else
				idle_count		<=	0;
			end if;
			SPI_Trigger_d		<=	SPI_Trigger;
			SPI_Trigger_d_d	<=	SPI_Trigger_d;
			
			if SPI_Trigger_d_d='0' and SPI_Trigger_d='1' then
				MAIN_STATE<=ACTIVE;
				if SPI_R_W_BAR='1' then
					SUB_STATE <= READ_STATE;
				else
					SUB_STATE <= WRITE_STATE;
				end if;
				SPI_BUSY<='1';
				SPI_CS<=SPI_CS_ACTIVE_STATE;
			else
				SPI_CS<=not(SPI_CS_ACTIVE_STATE);
			end if;	
			
			SPI_MOSI			<=	'0';
			bit_count_tx	<=	0;
			bit_count_track_tx<=0;
			bit_count_rx	<=	0;
			bit_count_track_rx<=0;	
			LE_Count		<=	0;			
			spi_latch_int	<=	'0';
			SPI_LE		<= '0';
		when ACTIVE=>
			case(SUB_STATE) is
			
			when READ_STATE=>

				if (bit_count_track_tx+bit_count_tx)<(SPI_NO_OF_BITS_TX_INT-1) then
					spi_latch_int<='1';
					if (bit_count_tx>= (0) and bit_count_tx<=(6)) then
						if SPI_MSB_FIRST_LSB_FIRST_BAR_BIT='0' then
							SPI_MOSI			<=		SPI_data_tx(bit_count_track_tx+bit_count_tx);
							SPI_data_rx(bit_count_track_tx+bit_count_tx)		<=	SPI_MISO;
						else
							SPI_MOSI			<=		SPI_data_tx(bit_count_track_tx+7-bit_count_tx);
							SPI_data_rx(bit_count_track_tx+7-bit_count_tx)	<=	SPI_MISO;
						end if;						
						bit_count_tx			<=		bit_count_tx+1;
					elsif (bit_count_tx=(7)) then
						if SPI_MSB_FIRST_LSB_FIRST_BAR_BIT='0' then
							SPI_MOSI			<=		SPI_data_tx(bit_count_track_tx+bit_count_tx);
							SPI_data_rx(bit_count_track_tx+bit_count_tx)		<=	SPI_MISO;
						else
							SPI_MOSI			<=		SPI_data_tx(bit_count_track_tx+7-bit_count_tx);
							SPI_data_rx(bit_count_track_tx+7-bit_count_tx)	<=	SPI_MISO;							
						end if;	
						
						bit_count_tx			<=		0;
						bit_count_track_tx	<=		bit_count_track_tx+8;					
					end if;
				elsif (bit_count_track_tx+bit_count_tx)=(SPI_NO_OF_BITS_TX_INT-1) then
					spi_latch_int<='1';
					if (bit_count_tx>= (0) and bit_count_tx<=(6)) then
						if SPI_MSB_FIRST_LSB_FIRST_BAR_BIT='0' then
							SPI_MOSI			<=		SPI_data_tx(bit_count_track_tx+bit_count_tx);
							SPI_data_rx(bit_count_track_tx+bit_count_tx)		<=	SPI_MISO;
						else
							SPI_MOSI			<=		SPI_data_tx(bit_count_track_tx+7-bit_count_tx);
							SPI_data_rx(bit_count_track_tx+7-bit_count_tx)	<=	SPI_MISO;
						end if;						
						bit_count_tx			<=		bit_count_tx+1;
					elsif (bit_count_tx=(7)) then
						if SPI_MSB_FIRST_LSB_FIRST_BAR_BIT='0' then
							SPI_MOSI			<=		SPI_data_tx(bit_count_track_tx+bit_count_tx);
							SPI_data_rx(bit_count_track_tx+bit_count_tx)		<=	SPI_MISO;
						else
							SPI_MOSI			<=		SPI_data_tx(bit_count_track_tx+7-bit_count_tx);
							SPI_data_rx(bit_count_track_tx+7-bit_count_tx)	<=	SPI_MISO;							
						end if;							
						bit_count_tx			<=		0;
						bit_count_track_tx	<=		bit_count_track_tx+8;					
					end if;
				elsif (bit_count_track_tx+bit_count_tx)=(SPI_NO_OF_BITS_TX_INT) then
					--CLK_EDGE<=not(CPOL);
						if SPI_MSB_FIRST_LSB_FIRST_BAR_BIT='0' then
							SPI_MOSI			<=		SPI_data_tx(bit_count_track_tx+bit_count_tx);
							SPI_data_rx(bit_count_track_tx+bit_count_tx)		<=	SPI_MISO;
						else
							SPI_MOSI			<=		SPI_data_tx(bit_count_track_tx+7-bit_count_tx);
							SPI_data_rx(bit_count_track_tx+7-bit_count_tx)	<=	SPI_MISO;
						end if;						
						bit_count_tx			<=		bit_count_tx+1;					
				else				
						CLK_EDGE				<=			(CPOL);
						SPI_MOSI				<=			'0';
						spi_latch_int		<=			'0';
						MAIN_STATE			<=			IDLE;
						SPI_BUSY				<=			'0';	
--					
--					if (bit_count_track_rx+bit_count_rx)<=(SPI_NO_OF_BITS_RX_INT-1) then
--						spi_latch_int<='1';
--						SPI_MOSI				<=			'0';
--						if (bit_count_rx>= (0) and bit_count_rx<=(6)) then
--							if SPI_MSB_FIRST_LSB_FIRST_BAR_BIT='0' then
--								SPI_data_rx(bit_count_track_rx+bit_count_rx)		<=	SPI_MISO;	
--							else
--								SPI_data_rx(bit_count_track_rx+7-bit_count_rx)	<=	SPI_MISO;										
--							end if;
--							bit_count_rx			<=		bit_count_rx+1;
--						elsif (bit_count_rx=(7)) then
--							if SPI_MSB_FIRST_LSB_FIRST_BAR_BIT='0' then
--								SPI_data_rx(bit_count_track_rx+bit_count_rx)		<=	SPI_MISO;	
--							else
--								SPI_data_rx(bit_count_track_rx+7-bit_count_rx)	<=	SPI_MISO;										
--							end if;	
--							bit_count_rx			<=		0;
--							bit_count_track_rx	<=		bit_count_track_rx+8;					
--						end if;
--					else
--						CLK_EDGE				<=			(CPOL);
--						SPI_MOSI				<=			'0';
--						spi_latch_int		<=			'0';
--						MAIN_STATE			<=			IDLE;
--						SPI_BUSY				<=			'0';				
--					end if;
			
				end if;


			
			when WRITE_STATE=>
			
				if (bit_count_track_tx+bit_count_tx)<=(SPI_NO_OF_BITS_TX_INT-1) then
					spi_latch_int<='1';
					if (bit_count_tx>= (0) and bit_count_tx<=(6)) then
						if SPI_MSB_FIRST_LSB_FIRST_BAR_BIT='0' then
							SPI_MOSI			<=		SPI_data_tx(bit_count_track_tx+bit_count_tx);
						else
							SPI_MOSI			<=		SPI_data_tx(bit_count_track_tx+7-bit_count_tx);										
						end if;
						bit_count_tx			<=		bit_count_tx+1;
					elsif (bit_count_tx=(7)) then
						if SPI_MSB_FIRST_LSB_FIRST_BAR_BIT='0' then
							SPI_MOSI			<=		SPI_data_tx(bit_count_track_tx+bit_count_tx);
						else
							SPI_MOSI			<=		SPI_data_tx(bit_count_track_tx+7-bit_count_tx);										
						end if;		
						bit_count_tx			<=		0;
						bit_count_track_tx	<=		bit_count_track_tx+8;					
					end if;
				else
					SPI_MOSI				<=			'0';
					spi_latch_int		<=			'0';
					SUB_STATE			<=			LE_STATE;
					SPI_BUSY				<=			'0';				
				end if;
				
			when LE_STATE=>
					if LE_Count<=LE_COUNT_THR then
						SPI_MOSI				<=			'0';
						spi_latch_int		<=			'0';
					
						SPI_BUSY				<=			'0';				
						SPI_LE				<=			'1';
						SPI_CS				<=			not(SPI_CS_ACTIVE_STATE);
						LE_Count				<=			LE_Count+1;	
					else
						SPI_LE				<=			'0';
						MAIN_STATE			<=			IDLE;
					end if;
			
			when others =>
			end case;
			
		when others =>
		end case;	
	
	end if;
 
end if;
end process;



process(RESET,spi_latch_int,SPI_CLK_offset_d_d)
begin
	if RESET='0' then
		SPI_SCLK	<=	CPOL;
	elsif  spi_latch_int='1' then
		if CPHA='1' then
			SPI_SCLK <= SPI_CLK_offset_d_d;
		else
			SPI_SCLK <= not(SPI_CLK_offset_d_d);
		end if;
	else
		SPI_SCLK	<=	CPOL;
	end if;

end process;





end Behavioral;

