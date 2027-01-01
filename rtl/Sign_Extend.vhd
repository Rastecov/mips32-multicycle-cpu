-- Async 16-32 bit immediate extender

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;


entity Sign_Extend is
Port (
    Immediate: IN STD_LOGIC_VECTOR(15 DOWNTO 0);
    ExtOp : IN STD_LOGIC;
    Extended : OUT STD_LOGIC_VECTOR(31 DOWNTO 0)

);
End sign_Extend;

architecture Behavioral of Sign_Extend is
SIGNAL sign_Extended : STD_LOGIC_VECTOR(31 DOWNTO 0);
SIGNAL Zero_Extended : STD_LOGIC_VECTOR(31 DOWNTO 0);
begin

sign_Extended <= STD_LOGIC_VECTOR(resize(signed(Immediate), 32));
Zero_Extended <= STD_LOGIC_VECTOR(resize(unsigned(Immediate), 32));

Extended <= Zero_Extended when (EXtOp = '1') else Sign_Extended;

end Behavioral;
