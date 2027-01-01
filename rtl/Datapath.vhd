library IEEE;
use IEEE.STD_LOGIC_1164.ALL;


entity Datapath is
 Port ( 
    Clock : in STD_LOGIC;
    Reset : in STD_LOGIC;

    --Control Signals from the control unit
    PCWrite : in STD_LOGIC;
    PCWriteCond : in STD_LOGIC;
    IorD : in STD_LOGIC;
    IRWrite : in STD_LOGIC;
    Register_Destination : in STD_LOGIC;
    MemtoReg : in STD_LOGIC_VECTOR (2 downto 0);
    Halfword : in STD_LOGIC;
    REGWrite : in STD_LOGIC;
    ALUSrcA : in STD_LOGIC_VECTOR (1 downto 0);
    ALUSrcB : in STD_LOGIC_VECTOR (1 downto 0);
    shamtSrc : in STD_LOGIC;
    PCSrc : in STD_LOGIC_VECTOR (1 downto 0);
    ALUOp : in STD_LOGIC_VECTOR (1 downto 0);
    mult_rst : in STD_LOGIC;
    Enable_High : in STD_LOGIC;
    Enable_Low : in STD_LOGIC;


    -- status signal sent to the control unit
    opcode : out STD_LOGIC_VECTOR (5 downto 0);
    Funct : out STD_LOGIC_VECTOR (5 downto 0);
    done : out STD_LOGIC;

    -- external memory interface
    MemoryDataIn : in STD_LOGIC_VECTOR (31 downto 0);
    MemoryAddress : out STD_LOGIC_VECTOR (31 downto 0);
    MemoryDataOut : out STD_LOGIC_VECTOR (31 downto 0)



 );
end Datapath;

architecture Behavioral of Datapath is

Component Register_N is
generic (
        N : integer := 32
    );
    Port (
        Clock : in STD_LOGIC;
        Reset : in STD_LOGIC;
        Enable : in STD_LOGIC;
        D : in STD_LOGIC_VECTOR (N-1  downto 0);
        Q : out STD_LOGIC_VECTOR (N-1  downto 0)
    );
end component;


 Component Register_File is
Port (
    Clock, Reset, RegWrite : IN STD_LOGIC;
    ReadRegister1, ReadRegister2,WriteRegister : IN STD_LOGIC_VECTOR (4 downto 0);
    WriteData: IN STD_LOGIC_VECTOR (31 downto 0);
    ReadData1, ReadData2: OUT STD_LOGIC_VECTOR (31 downto 0)
 );
end Component;


 Component Mux_2_N is
GENERIC ( N: Integer := 32);
 Port ( 
 In0: IN STD_LOGIC_VECTOR(N-1 DOWNTO 0);
 IN1 : IN STD_LOGIC_VECTOR(N-1 DOWNTO 0);
 Sel: IN STD_LOGIC;
 Y : OUT STD_LOGIC_VECTOR(N-1 DOWNTO 0)
 
 );
end Component;



Component Mux_4_N is
GENERIC ( N: Integer := 32);
 Port ( 
 In0: IN STD_LOGIC_VECTOR(N-1 DOWNTO 0);
 IN1 : IN STD_LOGIC_VECTOR(N-1 DOWNTO 0);
 IN2 : IN STD_LOGIC_VECTOR(N-1 DOWNTO 0);
 IN3 : IN STD_LOGIC_VECTOR(N-1 DOWNTO 0);
 Sel: IN STD_LOGIC_VECTOR(1 DOWNTO 0);
 Y : OUT STD_LOGIC_VECTOR(N-1 DOWNTO 0)
 
 );
end Component;


Component Mux_8_N is
GENERIC ( N: Integer := 32);
 Port ( 
 In0: IN STD_LOGIC_VECTOR(N-1 DOWNTO 0);
 IN1 : IN STD_LOGIC_VECTOR(N-1 DOWNTO 0);
 IN2 : IN STD_LOGIC_VECTOR(N-1 DOWNTO 0);
 IN3 : IN STD_LOGIC_VECTOR(N-1 DOWNTO 0);
 IN4 : IN STD_LOGIC_VECTOR(N-1 DOWNTO 0);
 IN5 : IN STD_LOGIC_VECTOR(N-1 DOWNTO 0);
 IN6 : IN STD_LOGIC_VECTOR(N-1 DOWNTO 0);
 IN7 : IN STD_LOGIC_VECTOR(N-1 DOWNTO 0);
 Sel: IN STD_LOGIC_VECTOR(2 DOWNTO 0);
 Y : OUT STD_LOGIC_VECTOR(N-1 DOWNTO 0)
 
 );
end Component;



Component Sign_Extend is
Port (
    Immediate: IN STD_LOGIC_VECTOR(15 DOWNTO 0);
    ExtOp : IN STD_LOGIC;
    Extended : OUT STD_LOGIC_VECTOR(31 DOWNTO 0)

);
end Component;


Component Load_data_select is
Port (
    Memory_Data : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
    Address_Bit_1: IN STD_LOGIC;
    HalfWord: IN STD_LOGIC;
    LOAD_DATA : OUT std_LOGIC_VECTOR(31 DOWNTO 0)

 );
end Component;

Component Count_Leading_Ones is
Port ( 
    Clock : IN STD_LOGIC;
    Reset : IN STD_LOGIC;
    A: IN STD_LOGIC_VECTOR(31 DOWNTO 0);
    R: OUT STD_LOGIC_VECTOR(31 DOWNTO 0)
    
    );
end Component;

 Component Multiplier_AM is
	generic (
		WIDTH : positive := 32
	);
	port (
		A     : in  std_logic_vector(WIDTH-1 downto 0);
		B     : in  std_logic_vector(WIDTH-1 downto 0);
		R     : out std_logic_vector(2*WIDTH-1 downto 0);
		clk   : in  std_logic;
		rst   : in  std_logic;
		done  : out std_logic
	);
end Component;


Component ALU_Control is
Port ( 
ALUOp : in std_logic_vector(1 DOWNTO 0);
Opcode : in std_logic_vector(5 DOWNTO 0);
Funct : in std_logic_vector(5 DOWNTO 0);
ALU_Operation : OUT std_logic_vector (3 downto 0);
ExtOp : out std_logic
);
end Component;




Component ALU is
 Port ( 
 A : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
 B : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
 ALUOp : IN STD_LOGIC_VECTOR(3 DOWNTO 0);
 SHAMT : IN STD_LOGIC_VECTOR(4 DOWNTO 0);
 R : OUT STD_LOGIC_VECTOR(31 DOWNTO 0);
 Zero :OUT STD_LOGIC;
 Overflow : OUT STD_LOGIC);
end Component;



--internal signals

signal PC_current, PC_next : STD_LOGIC_VECTOR(31 DOWNTO 0);
signal PC_enable : STD_LOGIC;


signal Internal_Adress : STD_LOGIC_VECTOR(31 DOWNTO 0);
Signal Instruction : STD_LOGIC_VECTOR(31 DOWNTO 0);
Signal Memory_Data : STD_LOGIC_VECTOR(31 DOWNTO 0);
Signal Load_data : STD_LOGIC_VECTOR(31 DOWNTO 0);


Signal Opcode_internal : STD_LOGIC_VECTOR(5 DOWNTO 0);
Signal Funct_internal : STD_LOGIC_VECTOR(5 DOWNTO 0);


Signal Write_Address : STD_LOGIC_VECTOR(4 DOWNTO 0);
Signal Write_data : STD_LOGIC_VECTOR(31 DOWNTO 0);
Signal Read_data_1, Read_data_2 : STD_LOGIC_VECTOR(31 DOWNTO 0);


Signal A_current, B_current : STD_LOGIC_VECTOR(31 DOWNTO 0);

Signal Extended : STD_LOGIC_VECTOR(31 DOWNTO 0);
Signal Branch_offset : STD_LOGIC_VECTOR(31 DOWNTO 0);
Signal Jump_Address : STD_LOGIC_VECTOR(31 DOWNTO 0);
Signal Upper_immediate : STD_LOGIC_VECTOR(31 DOWNTO 0);
Signal ExtOp_internal : STD_LOGIC;


Signal ALU_Operand_A : STD_LOGIC_VECTOR(31 DOWNTO 0);
Signal ALU_Operand_B : STD_LOGIC_VECTOR(31 DOWNTO 0);
Signal Shift_Amount : STD_LOGIC_VECTOR(4 DOWNTO 0);
signal ALU_Operation : STD_LOGIC_VECTOR(3 DOWNTO 0);
signal ALU_Result : STD_LOGIC_VECTOR(31 DOWNTO 0);
Signal ALUOut_Current : STD_LOGIC_VECTOR(31 DOWNTO 0);
signal Zero_internal : STD_LOGIC;

Signal CLO_Result : STD_LOGIC_VECTOR(31 DOWNTO 0);

Signal Product : STD_LOGIC_VECTOR(63 DOWNTO 0);
Signal product_high : STD_LOGIC_VECTOR(31 DOWNTO 0);
Signal product_low : STD_LOGIC_VECTOR(31 DOWNTO 0);
Signal High_current : STD_LOGIC_VECTOR(31 DOWNTO 0);
Signal Low_current : STD_LOGIC_VECTOR(31 DOWNTO 0);


--constant mapped to ports

signal Always_enabled : STD_LOGIC := '1';
signal Constant_Four : STD_LOGIC_VECTOR(31 DOWNTO 0) := X"00000004";
Signal unused_operand : STD_LOGIC_VECTOR(31 DOWNTO 0) := (others => '0');






begin
--PC and BNE when the Zero flag is low

PC_enable <= PCWrite or (PCWriteCond and not Zero_internal);

U_Program_Counter : Register_N
generic map (N => 32)
port map (
    Clock => Clock,
    Reset => Reset,
    Enable => PC_enable,
    D => PC_next,
    Q => PC_current
);


--Memory Address MUX

U_InstructionOrData_Address_MUX : Mux_2_N
generic map (N => 32)
port map (
    In0 => PC_current,
    In1 => ALUOut_Current,
    Sel => IorD,
    Y => Internal_Adress
);

--memory side register
U_instruction_Register : Register_N
generic map (N => 32)
port map (
    Clock => Clock,
    Reset => Reset,
    Enable => IRWrite,
    D => MemoryDataIn,
    Q => Instruction
);

U_Memory_Data_Register : Register_N
generic map (N => 32)
port map (
    Clock => Clock,
    Reset => Reset,
    Enable => Always_enabled,
    D => MemoryDataIn,
    Q => Memory_Data
);




--Load word or halfword from memory
U_Load_data_select : Load_data_select
port map (
    Memory_Data => Memory_Data,
    Address_Bit_1 => AluOut_Current(1),
    HalfWord => Halfword,
    LOAD_DATA => load_data
);


--Instruction fields
Opcode_internal <= Instruction(31 downto 26);
Funct_internal <= Instruction(5 downto 0);

opcode <= Opcode_internal;
Funct <= Funct_internal;


--Register file and it muxes

U_Register_Destination_Mux: Mux_2_N
generic map (N => 5)
port map (
    In0 => Instruction(20 downto 16),
    In1 => Instruction(15 downto 11),
    Sel => Register_Destination,
    Y => Write_Address
);

Upper_Immediate <= Instruction(15 downto 0) & X"0000";


U_MemtoReg_Mux: Mux_8_N
generic map (N => 32)
port map (
    In0 => ALUOut_Current,
    In1 => Load_data,
    In2 => CLO_Result,
    In3 => Upper_Immediate,
    In4 => High_current,
    In5 => Low_current,
    In6 => unused_operand,
    In7 => unused_operand,
    Sel => MemtoReg,
    Y => Write_data
);


U_Register_File : Register_File
port map (
    Clock => Clock,
    Reset => Reset,
    RegWrite => REGWrite,
    ReadRegister1 => Instruction(25 downto 21),
    ReadRegister2 => Instruction(20 downto 16),
    WriteRegister => Write_Address,
    WriteData => Write_data,
    ReadData1 => Read_data_1,
    ReadData2 => Read_data_2
);

U_A_Register : Register_N
generic map (N => 32)
port map (
    Clock => Clock,
    Reset => Reset,
    Enable => Always_enabled,
    D => Read_data_1,
    Q => A_current
);

U_B_Register : Register_N
generic map (N => 32)
port map (
    Clock => Clock,
    Reset => Reset,
    Enable => Always_enabled,
    D => Read_data_2,
    Q => B_current
);



--immediate extension and 2 shift left for branch offset
U_Sign_Extend : Sign_Extend
port map (
    Immediate => Instruction(15 downto 0),
    ExtOp => ExtOp_internal,
    Extended => Extended
);

Branch_offset <= Extended (29 downto 0) & "00";

Jump_Address <= PC_current(31 downto 28) & Instruction(25 downto 0) & "00";


--ALU and its muxes inputs
U_ALUSrc_A_Mux : Mux_4_N
generic map (N => 32)
port map (
    In0 => PC_current,
    In1 => A_current,
    In2 => B_current,
    In3 => unused_operand,
    Sel => ALUSrcA,
    Y => ALU_Operand_A
);

U_ALUSrc_B_Mux : Mux_4_N
generic map (N => 32)
port map (
    In0 => B_current,
    In1 => constant_Four,
    In2 => extended,
    In3 => branch_offset,
    Sel => ALUSrcB,
    Y => ALU_Operand_B
);


--Shift amount mux

U_Shamt_mux : Mux_2_N
generic map (N => 5)
port map (
    In0 => Instruction(10 downto 6),
    In1 => A_current(4 downto 0),
    Sel => shamtSrc,
    Y => Shift_Amount
);


U_ALU_Control : ALU_Control
port map (
    ALUOp => ALUOp,
    Opcode => Opcode_internal,
    Funct => Funct_internal,
    ALU_Operation => ALU_Operation,
    ExtOp => ExtOp_internal
);

U_ALU : ALU
port map (
    A => ALU_Operand_A,
    B => ALU_Operand_B,
    ALUOp => ALU_Operation,
    SHAMT => Shift_Amount,
    R => ALU_Result,
    Zero => Zero_internal,
    Overflow => open
);


U_ALUOut_Register : Register_N
generic map (N => 32)   
port map (
    Clock => Clock,
    Reset => Reset,
    Enable => Always_enabled,
    D => ALU_Result,
    Q => ALUOut_Current
);



--Count Leading Ones
U_CLO_Unit : Count_Leading_Ones
port map (
    Clock => Clock,
    Reset => Reset,
    A => A_current,
    R => CLO_Result
);

U_Multiplier : Multiplier_AM
generic map (
    WIDTH => 32
)   
port map (
    A => A_current,
    B => B_current,
    R => Product,
    clk => Clock,
    rst => mult_rst,
    done => done
);

Product_high <= Product(63 downto 32);
Product_low <= Product(31 downto 0);



--High and Low registers

U_high_Register : Register_N
generic map (N => 32)
port map (
    Clock => Clock,
    Reset => Reset,
    Enable => Enable_High,
    D => Product_high,
    Q => High_current
);


U_low_Register : Register_N
generic map (N => 32)
port map (
    Clock => Clock,
    Reset => Reset,
    Enable => Enable_Low,
    D => Product_low,
    Q => Low_current
);


--PC Source MUX

U_PC_Source_Mux : Mux_4_N
generic map (N => 32)
port map (
    In0 => ALU_Result,
    In1 => ALUOut_Current,
    In2 => Jump_Address,
    In3 => A_current,
    Sel => PCSrc,
    Y => PC_next
);


--External memory interface
MemoryAddress <= Internal_Adress;
MemoryDataOut <= B_current;



end Behavioral;
