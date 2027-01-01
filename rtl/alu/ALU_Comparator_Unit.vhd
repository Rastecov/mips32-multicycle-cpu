library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;


entity ALU_Comparator_Unit is
 Port (
    A_31 : IN STD_LOGIC;
    B_31 : IN STD_LOGIC;
    S_31 : IN STD_LOGIC;
    CO : IN STD_LOGIC;
    ALUOP : IN STD_LOGIC_VECTOR(1 DOWNTO 0) ;
      R  : OUT STD_LOGIC_VECTOR(31 DOWNTO 0));
 

end ALU_Comparator_Unit;

architecture dataflow of ALU_Comparator_Unit is
SIGNAL temp: STD_LOGIC_VECTOR(5 DOWNTO 0);

begin
temp <= ALUOP & A_31 & B_31 & S_31 & CO;

R <= X"00000001" WHEN STD_MATCH(temp, "10001-")ELSE
     X"00000001" WHEN STD_MATCH(temp, "10111-")ELSE
     X"00000001" WHEN STD_MATCH(temp, "1010--")ELSE
     X"00000001" WHEN STD_MATCH(temp, "11---0")ELSE
     X"00000000";


end dataflow;
