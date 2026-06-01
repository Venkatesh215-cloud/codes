----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 12.12.2025 11:40:07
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

entity Top_Module is
Port (
			clk100		: in std_logic;
			spi_cs		: out std_logic;
			spi_sclk	: out std_logic;
			spi_mosi	: out std_logic;
			uart_tx		: out std_logic
		

 );
end Top_Module;

architecture Behavioral of Top_Module is

	constant 	sec_cnt_max : integer := 100000000;
	signal 		sec_cnt 	: integer range 0 to sec_cnt_max := 0;
	signal 		start_spi 	: std_logic := '0';
	


	constant 	spi_div 	: integer := 50;
	signal 		spi_cnt 	: integer range 0 to spi_div - 1 := 0;
	
	signal 		sclk_r 		: std_logic := '0';
	signal 		cs_r 		: std_logic := '1';
	signal 		mosi_r 		: std_logic := '0';
	
	signal 		tx_data 	: std_logic_vector(7 downto 0) := X"A5";
	signal      rx_data 	: std_logic_vector(7 downto 0) := (others => '0');
	
	signal 		bit_idx 	: integer range 0 to 7 := 7;
	signal 		spi_busy 	: std_logic := '0';
	signal 		spi_done 	: std_logic := '0';
	
	
	type 		uart_state_type is (idle, start, data, stop);
	signal 		state 		: uart_state_type := idle;
	constant 	baud_div 	: integer := 10416;		
	signal 		u_cnt 		: integer range 0 to baud_div -1 := 0;
	signal 		u_bit 		: integer range 0 to 7 := 0;
	signal 		u_data 		: std_logic_vector(7 downto 0);
	signal 		tx_r 		: std_logic := '1';
		
	
begin

uart_tx <= tx_r;
spi_cs <= cs_r;
spi_sclk <= sclk_r;
spi_mosi <= mosi_r;

	process(clk100)
	begin
		if rising_edge(clk100) then
			if sec_cnt = sec_cnt_max then
				sec_cnt <= 0;
				start_spi <= '1';
			else
				sec_cnt <= sec_cnt + 1;
				start_spi <= '0';
			end if;
		end if;
				
	end process;

	process(clk100)
	begin
		if rising_edge(clk100) then
			spi_done <= '0';
			
			if spi_busy <= '0' then
				if start_spi = '1' then
					spi_busy <= '1';
					cs_r <= '0';
					sclk_r <= '0';
					spi_cnt <= 0;
					bit_idx <= 7;
				end if;
			else
				if spi_cnt = spi_div -1 then
					spi_cnt <= 0;
					sclk_r <= not sclk_r;
					
					if sclk_r = '0' then
						mosi_r <= tx_data(bit_idx);
					else
						rx_data(bit_idx) <= mosi_r;
						
						if bit_idx = 0 then
							spi_busy <= '0';
							spi_done <= '1';
							cs_r <= '1';
						else
							bit_idx <= bit_idx - 1;
						end if;
					end if;
				else
					spi_cnt <= spi_cnt + 1;
				end if;
			end if;
		end if;
	end process;


	process(clk100)
	begin
		if rising_edge(clk100) then
			case state is
				when idle =>
					tx_r <= '1';
					if spi_done = '1' then
						u_data <= rx_data;
						state <= start;
						u_cnt <= 0;
						u_bit <= 0;
					end if;
							
				
				when start =>
					tx_r <= '0';
					if u_cnt = baud_div -1 then
						u_cnt <= 0;
						state <= data;
					else
						u_cnt <= u_cnt + 1;
					end if;
					
				when data =>
					tx_r <= u_data(u_bit);
					if u_cnt = baud_div - 1 then
						u_cnt<= 0;
						if u_bit = 7 then
							state <= stop;
						else
							u_bit <= u_bit + 1;
						end if;
					else
						u_cnt <= u_cnt + 1;
					end if;
				
				when stop =>
					tx_r <= '1';
					if u_cnt = baud_div - 1 then
						u_cnt <= 0;
						state <= idle;
					else
						u_cnt <= u_cnt + 1;
					end if;
			end case;
		end if;
	end process;
end Behavioral;
