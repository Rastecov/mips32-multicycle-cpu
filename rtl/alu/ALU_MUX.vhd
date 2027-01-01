library IEEE;
use IEEE.STD_LOGIC_1164.ALL;


entity ALU_MUX is
Port (
    LogicalR : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
    ArithR  : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
    CompR    : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
    shiftR    : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
    sel      : IN STD_LOGIC_VECTOR(1 DOWNTO 0);
    R  :  OUT STD_LOGIC_VECTOR(31 DOWNTO 0)

 );
end ALU_MUX;

architecture dataflow of ALU_MUX is

begin

WITH Sel SELECT
R <= LogicalR WHEN "00",
     ArithR WHEN "01",
     CompR WHEN "10",
     ShiftR WHEN OTHERS;

end dataflow;
