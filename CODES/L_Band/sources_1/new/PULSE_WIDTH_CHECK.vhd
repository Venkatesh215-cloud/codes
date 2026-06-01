----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 30.08.2021 12:09:03
-- Design Name: 
-- Module Name: clock_with_duty_cycle - Behavioral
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



entity PULSE_WIDTH_CHECK is
port
	 (
	  RST              : in     std_logic;
	  CLK_IN           : in     std_logic;
	  SIG_IN           : in     std_logic;
	  STATUS           : out    std_logic
	 );
end PULSE_WIDTH_CHECK;

architecture Behavioral of PULSE_WIDTH_CHECK is


SIGNAL COUNT_LOW:INTEGER;
SIGNAL COUNT_HIGH:INTEGER;

SIGNAL SIG_IN_D:STD_LOGIC;
SIGNAL SIG_IN_D_D:STD_LOGIC;

CONSTANT PULSE_WIDTH_LIMIT_us: INTEGER := 2010; 
CONSTANT CLK_PERIOD_ns: INTEGER := 20;


--attribute mark_debug                            : string;


--attribute mark_debug of RST                     : signal is "true";
--attribute mark_debug of COUNT_HIGH              : signal is "true";
--attribute mark_debug of COUNT_LOW               : signal is "true";
--attribute mark_debug of SIG_IN_D                : signal is "true";
--attribute mark_debug of SIG_IN_D_D              : signal is "true";
--attribute mark_debug of STATUS                  : signal is "true";

begin




PROCESS(RST,CLK_IN)
BEGIN
	IF RST='0' THEN
		COUNT_HIGH<=0;
		COUNT_LOW<=0;
		
		SIG_IN_D<='0';
		SIG_IN_D_D<='0';
		STATUS<='0';
		
	ELSIF RISING_EDGE(CLK_IN) THEN
		
		SIG_IN_D<=SIG_IN;
		SIG_IN_D_D<=SIG_IN_D;
	
		IF (SIG_IN_D_D='0' and SIG_IN_D='1') THEN
            if (COUNT_HIGH)<=(((PULSE_WIDTH_LIMIT_us)*(1000))/(CLK_PERIOD_ns)) then
                STATUS<='0';
            else
                STATUS<='1';
            end if;
			COUNT_HIGH<=0;
			COUNT_LOW<=0;
		ELSIF (SIG_IN_D_D='0' and SIG_IN_D='0') THEN
				COUNT_LOW<=COUNT_LOW+1;
		ELSIF (SIG_IN_D_D='1' and SIG_IN_D='1') THEN
                if (COUNT_HIGH)<=(((PULSE_WIDTH_LIMIT_us)*(1000))/(CLK_PERIOD_ns)) then
                    STATUS<='0';
                    COUNT_HIGH<=COUNT_HIGH+1;
                else
                    STATUS<='1';                    
                end if;						
		ELSE		
				COUNT_HIGH<=COUNT_HIGH+1;			
		END IF;
		
	END IF;

END PROCESS;



end Behavioral;



