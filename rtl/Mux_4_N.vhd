library IEEE;
use IEEE.STD_LOGIC_1164.ALL;


entity Mux_4_N is
GENERIC ( N: Integer := 32);
 Port ( 
 In0: IN STD_LOGIC_VECTOR(N-1 DOWNTO 0);
 IN1 : IN STD_LOGIC_VECTOR(N-1 DOWNTO 0);
 IN2 : IN STD_LOGIC_VECTOR(N-1 DOWNTO 0);
 IN3 : IN STD_LOGIC_VECTOR(N-1 DOWNTO 0);
 Sel: IN STD_LOGIC_VECTOR(1 DOWNTO 0);
 Y : OUT STD_LOGIC_VECTOR(N-1 DOWNTO 0)
 
 );
end Mux_4_N;

architecture Behavioral of Mux_4_N is

begin

WITH Sel select
Y <= In0 when "00",
    In1 when "01",
    In2 when "10",
    In3 when others;

end Behavioral;
