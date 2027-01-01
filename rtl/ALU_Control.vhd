library IEEE;
use IEEE.STD_LOGIC_1164.ALL;


entity ALU_Control is
Port ( 
ALUOp : in std_logic_vector(1 DOWNTO 0);
Opcode : in std_logic_vector(5 DOWNTO 0);
Funct : in std_logic_vector(5 DOWNTO 0);
ALU_Operation : OUT std_logic_vector (3 downto 0);
ExtOp : out std_logic
);
end ALU_Control;

architecture Behavioral of ALU_Control is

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
constant ALU_STLU : std_logic_vector(3 downto 0) := "1011";

constant ALU_SLL : std_logic_vector(3 downto 0) := "1100";
constant ALU_SRL : std_logic_vector(3 downto 0) := "1110";
constant ALU_SRA : std_logic_vector(3 downto 0) := "1111";


--opcodes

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

begin

Decode_Process : process(ALUOp, Opcode, Funct)
begin

--default
ALU_Operation <= ALU_ADD;
ExtOP <= '0';



Case ALUOp is

-- Forced Add: PC +4 and address computation
when "00" => ALU_Operation <= ALU_ADD;
    
--Forced SUB : BNE comparison, Zero flag when 01
when "01" => ALU_Operation <= ALU_SUB;
    
    
    --Decode operations from instruction
    
    when others =>
    
    Case Opcode is
    
    --I_type ALU instructions
    
    WHEN OPCODE_ADDI => ALU_Operation <= ALU_ADD;
    
    WHEN OPCODE_SLTI => ALU_Operation <= ALU_SLT;

--One immediate that is zero extended
WHEN OPCODE_ORI => 
    ALU_Operation <= ALU_OR;
    EXTOp <= '1';
    
    
--R_type instructions  selected by Funct
WHEN OPCODE_RTYPE => 

Case FUNCT is 
WHEN FUNCT_ADDU => ALU_Operation <=ALU_ADDU;

WHEN FUNCT_SUB => ALU_Operation <= ALU_SUB;
    
WHEN FUNCT_AND => ALU_Operation <= ALU_AND;


--SLL and SLLV are the same ALU operation differs only in where SHAMT comes from 
WHEN FUNCT_SLL => ALU_Operation <= ALU_SLL;
WHEN FUNCT_SLLV => ALU_Operation <=ALU_SLL;
WHEN FUNCT_SRA => ALU_Operation <=ALU_SRA;
WHEN others => ALU_Operation <=ALU_ADD;

end case;

when others =>  ALU_Operation <=ALU_ADD;

end case;

end case;

end process;


end Behavioral;
