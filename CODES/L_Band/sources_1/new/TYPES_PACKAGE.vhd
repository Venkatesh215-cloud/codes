library IEEE;
use IEEE.STD_LOGIC_1164.all;

package TYPES_PACKAGE is

type FIFO_340_BY_008					is array (339 downto 000) of std_logic_vector (007 downto 000);
type FIFO_016_BY_007					is array (015 downto 000) of std_logic_vector (006 downto 000);
type fifo is array (99 downto 0) of std_logic_vector (7 downto 0);
end TYPES_PACKAGE;

package body TYPES_PACKAGE is

 
end TYPES_PACKAGE;
