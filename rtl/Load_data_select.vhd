--Format what came back from memory for LW and LH using Big Endian format
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;


entity Load_data_select is
Port (
    Memory_Data : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
    Address_Bit_1: IN STD_LOGIC;
    HalfWord: IN STD_LOGIC;
    LOAD_DATA : OUT std_LOGIC_VECTOR(31 DOWNTO 0)

 );
end Load_data_select;

architecture Behavioral of Load_data_select is

SIGNAL Selected_Half : STD_LOGIC_VECTOR(15 DOWNTO 0);
SIGNAL Extended_Half : STD_LOGIC_VECTOR(31 DOWNTO 0);

begin

--Slecting halfword
Selected_Half <= Memory_data(31 Downto 16) WHEN (Address_Bit_1 = '0')
    else Memory_data(15 downto 0);
    
--Halfword sign bit replicated when LH is a signed load
Extended_half <= std_logic_vector(resize(signed(Selected_Half), 32));


Load_Data <= Extended_Half WHEN (Halfword = '1') ELSE Memory_Data;


end Behavioral;
