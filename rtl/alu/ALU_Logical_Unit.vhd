library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity ALU_Logical_Unit is
 Port (
      A : In STD_LOGIC_VECTOR(31 DOWNTO 0);
      B : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
      OP : IN STD_LOGIC_VECTOR(1 DOWNTO 0) ;
      R  : OUT STD_LOGIC_VECTOR(31 DOWNTO 0));
end ALU_Logical_Unit;

architecture dataflow of ALU_Logical_Unit is

begin
    WITH OP SELECT
    R <= A AND B WHEN "00",
         A OR B WHEN "01",
         A XOR B WHEN "10",
         A NOR B WHEN OTHERS;
    

end dataflow;
