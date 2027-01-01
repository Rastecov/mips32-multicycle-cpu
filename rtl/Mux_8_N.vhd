library IEEE;
use IEEE.STD_LOGIC_1164.ALL;


entity Mux_8_N is
GENERIC ( N: Integer := 32);
 Port ( 
 In0: IN STD_LOGIC_VECTOR(N-1 DOWNTO 0);
 IN1 : IN STD_LOGIC_VECTOR(N-1 DOWNTO 0);
 IN2 : IN STD_LOGIC_VECTOR(N-1 DOWNTO 0);
 IN3 : IN STD_LOGIC_VECTOR(N-1 DOWNTO 0);
 IN4 : IN STD_LOGIC_VECTOR(N-1 DOWNTO 0);
 IN5 : IN STD_LOGIC_VECTOR(N-1 DOWNTO 0);
 IN6 : IN STD_LOGIC_VECTOR(N-1 DOWNTO 0);
 IN7 : IN STD_LOGIC_VECTOR(N-1 DOWNTO 0);
 Sel: IN STD_LOGIC_VECTOR(2 DOWNTO 0);
 Y : OUT STD_LOGIC_VECTOR(N-1 DOWNTO 0)
 
 );
end Mux_8_N;

architecture Behavioral of Mux_8_N is

begin

WITH Sel select
Y <= In0 when "000",
    In1 when "001",
    In2 when "010",
    In3 when "011",
    In4 when "100",
    In5 when "101",
    In6 when "110",
    In7 when others;

end Behavioral;
