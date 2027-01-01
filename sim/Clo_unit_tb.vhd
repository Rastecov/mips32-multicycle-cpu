library IEEE;
use IEEE.STD_LOGIC_1164.ALL;


entity Clo_unit_tb is
--Port ( );
end Clo_unit_tb;

architecture Behavioral of Clo_unit_tb is

Component Count_Leading_Ones is
Port ( 
    Clock : IN STD_LOGIC;
    Reset : IN STD_LOGIC;
    A: IN STD_LOGIC_VECTOR(31 DOWNTO 0);
    R: OUT STD_LOGIC_VECTOR(31 DOWNTO 0)
    
    );
end Component;

signal Clock : std_logic := '0';
signal Reset : std_logic := '0';
signal A :  STD_LOGIC_VECTOR(31 DOWNTO 0) := (others => '0');
signal R : STD_LOGIC_VECTOR(31 DOWNTO 0);

Constant Clock_Period: time:= 10ns;

Constant Count_0 : STD_LOGIC_VECTOR(31 DOWNTO 0) := X"00000000";
Constant Count_1 : STD_LOGIC_VECTOR(31 DOWNTO 0) := X"00000001";
Constant Count_2 : STD_LOGIC_VECTOR(31 DOWNTO 0) := X"00000002";
Constant Count_3 : STD_LOGIC_VECTOR(31 DOWNTO 0) := X"00000003";
Constant Count_26 : STD_LOGIC_VECTOR(31 DOWNTO 0) := X"0000001A";
Constant Count_31 : STD_LOGIC_VECTOR(31 DOWNTO 0) := X"0000001F";
Constant Count_32 : STD_LOGIC_VECTOR(31 DOWNTO 0) := X"00000020";

begin

UUT: Count_Leading_Ones
    port map(
         Clock => Clock,
    Reset => Reset,
    A => A,
    R => R
    );


Clock_Process : process
begin
    Clock <= '0';
    wait for Clock_Period /2;
    Clock <= '1';
    
    wait for Clock_Period/2;
    end process;
    
    Stimulus_process : process
    begin
    
    Reset <= '1';
    wait for Clock_Period;
    Reset <= '0';
    
    
    wait until falling_edge(Clock);
    A <= X"00000000";
    wait until rising_edge(Clock);
    
    wait for 1ns;
    
    Assert(R=Count_0) report "All zeros must count 0 leading ones";
    
    wait until falling_edge(clock);
    A <=X"7FFFFFFF";
    
    wait until rising_edge(clock);
    wait for 1ns;
    assert(R= Count_0) report "A clear top bit must count 0, the ones below it do not lead";
    
    
    wait until falling_edge(Clock);
    A <=X"80000000";
    wait until rising_edge(Clock);
    wait for 1ns;
    Assert(R= Count_1) report "0x80000000 must count 1 leading one";
    
 wait until falling_edge(Clock);   
    A <=X"C0000000";    
    wait until rising_edge(Clock);
    wait for 1ns;
    Assert(R= Count_2) report "0xC0000000 must count 2 leading one";
    
    
wait until falling_edge(Clock);   
    A <=X"E0000000";    
    wait until rising_edge(Clock);
    wait for 1ns;
    Assert(R= Count_3) report "0xC0000000 must count 3 leading one";    
    
   
   wait until falling_edge(Clock);   
    A <=X"D0000000";    
    wait until rising_edge(Clock);
    wait for 1ns;
    Assert(R= Count_2) report "0xD0000000 must count 2, 1 after zero does not count"; 
    
     wait until falling_edge(Clock);   
    A <=X"FFFFFFD3";    
    wait until rising_edge(Clock);
    wait for 1ns;
    Assert(R= Count_26) report "0xFFFFFFD3 must count 26 leading one"; 
    
    
    
    wait until falling_edge(Clock);   
    A <=X"FFFFFFFE";    
    wait until rising_edge(Clock);
    wait for 1ns;
    Assert(R= Count_31) report "0xFFFFFFFE must count 31, one short of the whole word"; 
    
    
    wait until falling_edge(Clock);   
    A <=X"FFFFFFFF";    
    wait until rising_edge(Clock);
    wait for 1ns;
    Assert(R= Count_32) report "widest answer, all ones must count 32"; 
    
    
wait;
end process;
end Behavioral;
