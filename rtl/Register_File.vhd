library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;


entity Register_File is
Port (
    Clock, Reset, RegWrite : IN STD_LOGIC;
    ReadRegister1, ReadRegister2,WriteRegister : IN STD_LOGIC_VECTOR (4 downto 0);
    WriteData: IN STD_LOGIC_VECTOR (31 downto 0);
    ReadData1, ReadData2: OUT STD_LOGIC_VECTOR (31 downto 0)
 );
end Register_File;

architecture Structural of Register_File is

component Register_N is
generic(
N: integer:=32);

port(
D : IN STD_LOGIC_VECTOR(N-1 DOWNTO 0);
Enable, Reset, Clock : IN STD_LOGIC;     
 Q: OUT STD_LOGIC_VECTOR(N-1 DOWNTO 0)
);

END component;

type Register_Array is array(0 to 31) of std_logic_vector(31 downto 0);
constant GPR_zero_Address : std_logic_vector (4 downto 0) := "00000";

signal Register_Out: Register_Array;
signal Write_enable : std_logic_vector(31 downto 0);


begin

--Write address decoder when RegWrite is high and gpr 0 is never enabled
write_decoder : process(RegWrite, WriteRegister)
begin
Write_enable <= (others =>'0');
if(RegWrite = '1') and (WriteRegister /= GPR_Zero_Address) then
    Write_Enable(to_integer(unsigned(WriteRegister))) <= '1';
    end if;
end process;


--The 32 general purpose registers
General_Purpose_Registers: for Index in 0 to 31 generate
GPR : Register_N
      generic map(
        N => 32
        )
        
        port map(
        Clock =>  Clock,
        Reset => Reset,
        Enable => Write_enable (Index),
        D => WriteData,
        Q => Register_Out(Index)
        );


end generate;

-- two async 32:1 read muxes
ReadData1 <= Register_Out(to_integer(unsigned(ReadRegister1)));
ReadData2 <= Register_Out(to_integer(unsigned(ReadRegister2)));


end Structural;
