library IEEE;
use IEEE.STD_LOGIC_1164.ALL;


entity ALU_controls_tb is
--  Port ( );
end ALU_controls_tb;

architecture Behavioral of ALU_controls_tb is

Component ALU_Control is
Port ( 
ALUOp : in std_logic_vector(1 DOWNTO 0);
Opcode : in std_logic_vector(5 DOWNTO 0);
Funct : in std_logic_vector(5 DOWNTO 0);
ALU_Operation : OUT std_logic_vector (3 downto 0);
ExtOp : out std_logic
);
end Component;


Signal ALUOp :  std_logic_vector(1 DOWNTO 0) := (others => '0');
Signal Opcode : std_logic_vector(5 DOWNTO 0):= (others => '0');
Signal Funct :  std_logic_vector(5 DOWNTO 0):= (others => '0');
Signal ALU_Operation :  std_logic_vector (3 downto 0);
Signal ExtOp : std_logic;

Constant Settle_time : time := 10 ns;


--ALUOp encodings

constant ALU_AND : std_logic_vector(3 downto 0) := "0000";
constant ALU_OR : std_logic_vector(3 downto 0) := "0001";
constant ALU_XOR : std_logic_vector(3 downto 0) := "0010";
constant ALU_NOR : std_logic_vector(3 downto 0) := "0011";

constant ALU_ADD : std_logic_vector(3 downto 0) := "0100";
constant ALU_ADDU : std_logic_vector(3 downto 0) := "0101";
constant ALU_SUB : std_logic_vector(3 downto 0) := "0110";
constant ALU_SUBU : std_logic_vector(3 downto 0) := "0111";

constant ALU_SLT : std_logic_vector(3 downto 0) := "1010";
constant ALU_SLTU : std_logic_vector(3 downto 0) := "1011";

constant ALU_SLL : std_logic_vector(3 downto 0) := "1100";
constant ALU_SRL : std_logic_vector(3 downto 0) := "1110";
constant ALU_SRA : std_logic_vector(3 downto 0) := "1111";


--opcodes

Constant Force_ADD :  std_logic_vector(1 downto 0) := "00";
Constant Force_SUB:  std_logic_vector(1 downto 0) := "01";
Constant From_Opcode :  std_logic_vector(1 downto 0) := "10";

Constant OPCODE_RTYPE : std_logic_vector(5 DOWNTO 0) := "000000";
Constant OPCODE_ADDI : std_logic_vector(5 DOWNTO 0) := "001000";
Constant OPCODE_SLTI : std_logic_vector(5 DOWNTO 0) := "001010";
Constant OPCODE_ORI : std_logic_vector(5 DOWNTO 0) := "001101";

--Functions codes of R_type
Constant FUNCT_SLL : std_logic_vector(5 DOWNTO 0) := "000000";
Constant FUNCT_SRA: std_logic_vector(5 DOWNTO 0) := "000011";
Constant FUNCT_SLLV: std_logic_vector(5 DOWNTO 0) := "000100";
Constant FUNCT_ADDU: std_logic_vector(5 DOWNTO 0) := "100001";
Constant FUNCT_SUB: std_logic_vector(5 DOWNTO 0) := "100010";
Constant FUNCT_AND: std_logic_vector(5 DOWNTO 0) := "100100";

constant Dont_Care_Funct : std_logic_vector(5 downto 0) := "000000";




begin

UUT: ALU_Control
port map(
    ALUOp => ALUOp,
    opcode => opcode,
    Funct => Funct,
    ALU_Operation => ALU_Operation,
    ExtOp => ExtOp 
    );
    
    Stimulus_Process: process
    begin
    
    ALUOP <= FORCE_ADD;
    Opcode <= OPCODE_RTYPE;
    FUNCT <= Dont_Care_Funct;
    
    wait for Settle_time;
    Assert(ALU_operation = ALU_ADD) report " A forced ADD did not produce the correct ADD code";
    assert(ExtOp = '0') report " A forced ADD must sign extend, not zero extend";

    ALUOP <= FORCE_SUB;
    wait for Settle_time;
    assert(ALU_operation = ALU_SUB) report " A forced SUB did not produce the correct SUB code";
    

    --Test I_type instructions

    ALUOP <= From_Opcode;
    opcode <= OPCODE_ADDI;
    wait for Settle_time;
    assert(ALU_operation = ALU_ADD) report " An ADDI instruction did not decode to an add operation";
    assert(ExtOp = '0') report " An ADDI instruction must sign extend, not zero extend";

    opcode <= OPCODE_SLTI;
    wait for Settle_time;
    assert(ALU_operation = ALU_SLT) report " An SLTI instruction did not decode to an SLT operation";
    assert(ExtOp = '0') report " An SLTI instruction must sign extend, not zero extend";

    opcode <= OPCODE_ORI;
    wait for Settle_time;
    assert(ALU_operation = ALU_OR) report " An ORI instruction did not decode to an OR operation";
    assert(ExtOp = '1') report " An ORI instruction must zero extend, not sign extend";


    --Test R_type instructions

opcode <= OPCODE_RTYPE;

  Funct <= FUNCT_ADDU;
    wait for Settle_time;
    assert(ALU_operation = ALU_ADDU) report " An ADDU instruction did not decode to an unsigned add operation";
    
    Funct <= FUNCT_SUB;
    wait for Settle_time;
    assert(ALU_operation = ALU_SUB) report " An SUB instruction did not decode to an SUB operation";

    Funct <= FUNCT_AND;
    wait for Settle_time;
    assert(ALU_operation = ALU_AND) report " An AND instruction did not decode to an AND operation";

    Funct <= FUNCT_SLL;
    wait for Settle_time;
    assert(ALU_operation = ALU_SLL) report " An SLL instruction did not decode to an SLL operation";
    
    Funct <= FUNCT_SLLV;
    wait for Settle_time;
    assert(ALU_operation = ALU_SLL) report " An SLLV must use the same ALU operation as SLL";

    Funct <= FUNCT_SRA;
    wait for Settle_time;
    assert(ALU_operation = ALU_SRA) report " An SRA instruction did not decode to an SRA operation";


    
  Funct <= "001000";
  wait for Settle_time;
  assert(ExtOp = '0') report " An unmapped function left the ExtOp asserted";
    
    wait;
    end process;



end Behavioral;
