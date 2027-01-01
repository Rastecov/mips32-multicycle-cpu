library IEEE;
use IEEE.STD_LOGIC_1164.ALL;


entity CPU is
    Port ( 
        Clock : in STD_LOGIC;
        Reset : in STD_LOGIC;
        MemoryDataIn : in STD_LOGIC_VECTOR (31 downto 0);
        MemoryAddress : out STD_LOGIC_VECTOR (31 downto 0);
        MemoryDataOut : out STD_LOGIC_VECTOR (31 downto 0);
        MemWrite : out STD_LOGIC
    );
end CPU;

architecture Structural of CPU is

Component Control_Unit is
    port (
        Clock       : in  std_logic;
        Reset       : in  std_logic;
        Opcode      : in  std_logic_vector(5 downto 0);
        Funct       : in  std_logic_vector(5 downto 0);
        done        : in  std_logic;
 
        PCWrite     : out std_logic;
        PCWriteCond : out std_logic;
        IorD        : out std_logic;
        MemWrite    : out std_logic;
        IRWrite     : out std_logic;
        Register_destination : out std_logic;
        MemtoReg    : out std_logic_vector(2 downto 0);
        HalfWord    : out std_logic;
        RegWrite    : out std_logic;
        ALUSrcA     : out std_logic_vector(1 downto 0);
        ALUSrcB     : out std_logic_vector(1 downto 0);
        ShamtSrc    : out std_logic;
        PCSource    : out std_logic_vector(1 downto 0);
        ALUOp       : out std_logic_vector(1 downto 0);
        Mult_rst    : out std_logic;
        Enable_HIGH       : out std_logic;
        Enable_LOW       : out std_logic
    );
end Component;




Component Datapath is
 Port ( 
    Clock : in STD_LOGIC;
    Reset : in STD_LOGIC;

    --Control Signals from the control unit
    PCWrite : in STD_LOGIC;
    PCWriteCond : in STD_LOGIC;
    IorD : in STD_LOGIC;
    IRWrite : in STD_LOGIC;
    Register_destination  : in STD_LOGIC;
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
 end Component;

 Signal PCWrite_Internal : STD_LOGIC;
 Signal PCWriteCond_Internal : STD_LOGIC;
 Signal IorD_Internal : STD_LOGIC;
 Signal IRWrite_Internal : STD_LOGIC;
 Signal RegisterDestination_Internal : STD_LOGIC;
Signal MemtoReg_Internal : STD_LOGIC_VECTOR (2 downto 0);
 Signal HalfWord_Internal : STD_LOGIC;
 Signal RegWrite_Internal : STD_LOGIC;
 Signal ALUSrcA_Internal : STD_LOGIC_VECTOR (1 downto 0);
 Signal ALUSrcB_Internal : STD_LOGIC_VECTOR (1 downto 0);
 Signal ShamtSrc_Internal : STD_LOGIC;
 Signal PCSource_Internal : STD_LOGIC_VECTOR (1 downto 0);
 Signal ALUOp_Internal : STD_LOGIC_VECTOR (1 downto 0);
 Signal Mult_rst_Internal : STD_LOGIC;
 Signal Enable_High_Internal : STD_LOGIC;
 Signal Enable_Low_Internal : STD_LOGIC;

 Signal Opcode_Internal : STD_LOGIC_VECTOR (5 downto 0);
 Signal Funct_Internal : STD_LOGIC_VECTOR (5 downto 0);
 Signal done_Internal : STD_LOGIC;


begin



U_control_unit : Control_Unit
    port map (
        Clock => Clock,
        Reset => Reset,
        Opcode => Opcode_Internal,
        Funct => Funct_Internal,
        done => done_Internal,

        PCWrite => PCWrite_Internal,
        PCWriteCond => PCWriteCond_Internal,
        IorD => IorD_Internal,
        MemWrite => MemWrite,
        IRWrite => IRWrite_Internal,
        Register_destination  => RegisterDestination_Internal,
        MemtoReg => MemtoReg_Internal,
        HalfWord => HalfWord_Internal,
        RegWrite => RegWrite_Internal,
        ALUSrcA => ALUSrcA_Internal,
        ALUSrcB => ALUSrcB_Internal,
        ShamtSrc => ShamtSrc_Internal,
        PCSource => PCSource_Internal,
        ALUOp => ALUOp_Internal,
        Mult_rst => Mult_rst_Internal,
        Enable_High => Enable_High_Internal,
        Enable_LOW => Enable_Low_Internal
    );




    U_datapath : Datapath
    port map (
        Clock => Clock,
        Reset => Reset,

        PCWrite => PCWrite_Internal,
        PCWriteCond => PCWriteCond_Internal,
        IorD => IorD_Internal,
        IRWrite => IRWrite_Internal,
        Register_destination  => RegisterDestination_Internal,
        MemtoReg => MemtoReg_Internal,
        HalfWord => HalfWord_Internal,
        REGWrite => RegWrite_Internal,
        ALUSrcA => ALUSrcA_Internal,
        ALUSrcB => ALUSrcB_Internal,
        shamtSrc => ShamtSrc_Internal,
        PCSrc => PCSource_Internal,
        ALUOp => ALUOp_Internal,
        mult_rst => Mult_rst_Internal,
        Enable_High => Enable_High_Internal,
        Enable_Low => Enable_Low_Internal,

        opcode => Opcode_Internal,
        Funct => Funct_Internal,
        done => done_Internal,

        MemoryDataIn => MemoryDataIn,
        MemoryAddress => MemoryAddress,
        MemoryDataOut => MemoryDataOut

    );





end Structural;
