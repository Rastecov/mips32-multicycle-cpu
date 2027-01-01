library IEEE;
use IEEE.STD_LOGIC_1164.ALL;


entity CPU_tb is
Port (
    clock : in std_logic;
    reset : in std_logic
 );
end CPU_tb;

architecture Structural of CPU_tb is

component CPU is
    Port (
        Clock         : in  std_logic;
        Reset         : in  std_logic;
        MemoryDataIn  : in  std_logic_vector(31 downto 0);
        MemoryAddress : out std_logic_vector(31 downto 0);
        MemoryDataOut : out std_logic_vector(31 downto 0);
        MemWrite      : out std_logic
    );
end component;



Component CPU_memory is
    Port (
        Clk      : in  std_logic;
        MemWrite : in  std_logic;
        addr     : in  std_logic_vector(31 downto 0);
        dataIn   : in  std_logic_vector(31 downto 0);
        dataOut  : out std_logic_vector(31 downto 0)
    );
end component;


signal Memory_Address  : std_logic_vector(31 downto 0);
signal Memory_Data_In  : std_logic_vector(31 downto 0);
signal Memory_Data_Out : std_logic_vector(31 downto 0);
signal Memory_Write    : std_logic;
signal clk : std_logic;




begin

clk <= Clock;

U_0 : CPU
    port map (
        Clock         => clk,
        Reset         => reset,
        MemoryDataIn  => Memory_Data_In,
        MemoryAddress => Memory_Address,
        MemoryDataOut => Memory_Data_Out,
        MemWrite      => Memory_Write
    );


    U_1 : CPU_memory
        port map (
            Clk      => clk,
            MemWrite => Memory_Write,
            addr     => Memory_Address,
            dataIn   => Memory_Data_Out,
            dataOut  => Memory_Data_In
        );


end Structural;
