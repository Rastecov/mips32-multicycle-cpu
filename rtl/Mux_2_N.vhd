library IEEE;
use IEEE.STD_LOGIC_1164.ALL;


entity Mux_2_N is
GENERIC ( N: Integer := 32);
 Port ( 
 In0: IN STD_LOGIC_VECTOR(N-1 DOWNTO 0);
 IN1 : IN STD_LOGIC_VECTOR(N-1 DOWNTO 0);
 Sel: IN STD_LOGIC;
 Y : OUT STD_LOGIC_VECTOR(N-1 DOWNTO 0)
 
 );
end Mux_2_N;

architecture Behavioral of Mux_2_N is

begin

Y <= In0 when(Sel = '0') else In1;

end Behavioral;
