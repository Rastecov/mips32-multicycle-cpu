library IEEE;
use IEEE.STD_LOGIC_1164.ALL;


entity Register_N is
GENERIC ( N: Integer := 32);
 Port ( 
 D : IN STD_LOGIC_VECTOR(N-1 DOWNTO 0);
Enable, Reset, Clock : IN STD_LOGIC;     
 Q: OUT STD_LOGIC_VECTOR(N-1 DOWNTO 0));

end Register_N;

architecture Behavioral of Register_N is

begin
Register_Process: process(Clock, Reset)
begin

    IF Reset = '1' THEN
        Q <= (OTHERS => '0');
    ELSIF (Clock'EVENT AND Clock = '1') THEN
        IF Enable = '1' THEN
        Q <= D ;
        END IF;
    END IF;
end process;

end Behavioral;
