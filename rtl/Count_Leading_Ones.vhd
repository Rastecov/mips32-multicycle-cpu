library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;


entity Count_Leading_Ones is
Port ( 
    Clock : IN STD_LOGIC;
    Reset : IN STD_LOGIC;
    A: IN STD_LOGIC_VECTOR(31 DOWNTO 0);
    R: OUT STD_LOGIC_VECTOR(31 DOWNTO 0)
    
    );
end Count_Leading_Ones;

architecture Behavioral of Count_Leading_Ones is

SIGNAL Leading_Ones: STD_LOGIC_VECTOR(31 downto 0);
 
begin

--Combinational Count 
Count_Process: process(A)
 variable Count: integer range 0 to 32;
 begin
 Count:=0;
 
 for Index in 31 downto 0 loop
 
 if(A(Index) = '1') and (Count = 31-Index) then
 Count := Count +1;
 end if;
 end loop;
 
 Leading_Ones <= STD_Logic_VECTOR(to_unsigned(Count,32));
 
 end process;
 
 
 --Output Register
 Register_Process: process(Clock, Reset)
 
begin
if(reset ='1') then
R <=(others => '0');
Elsif(Clock 'EVENT AND CLOCK = '1')then
R <= leading_Ones;
end if;
end process;

end Behavioral;
