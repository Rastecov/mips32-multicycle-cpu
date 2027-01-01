library IEEE;
use IEEE.STD_LOGIC_1164.ALL;


entity ALU is
 Port ( 
 A : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
 B : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
 ALUOp : IN STD_LOGIC_VECTOR(3 DOWNTO 0);
 SHAMT : IN STD_LOGIC_VECTOR(4 DOWNTO 0);
 R : OUT STD_LOGIC_VECTOR(31 DOWNTO 0);
 Zero :OUT STD_LOGIC;
 Overflow : OUT STD_LOGIC);
end ALU;

architecture structural of ALU is

COMPONENT ALU_Logical_Unit is
 Port (
      A : In STD_LOGIC_VECTOR(31 DOWNTO 0);
      B : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
      OP : IN STD_LOGIC_VECTOR(1 DOWNTO 0) ;
      R  : OUT STD_LOGIC_VECTOR(31 DOWNTO 0));
end COMPONENT;


COMPONENT Arith_Unit IS
   GENERIC (
      n       : positive := 32);
   PORT( 
      A       : IN     std_logic_vector (n-1 DOWNTO 0);
      B       : IN     std_logic_vector (n-1 DOWNTO 0);
      C_op    : IN     std_logic_vector (1 DOWNTO 0);
      CO      : OUT    std_logic;
      OFL     : OUT    std_logic;
      S       : OUT    std_logic_vector (n-1 DOWNTO 0);
      Z       : OUT    std_logic
   );


END COMPONENT ;


COMPONENT ALU_Comparator_Unit is
 Port (
    A_31 : IN STD_LOGIC;
    B_31 : IN STD_LOGIC;
    S_31 : IN STD_LOGIC;
    CO : IN STD_LOGIC;
    ALUOp : IN STD_LOGIC_VECTOR(1 DOWNTO 0) ;
      R  : OUT STD_LOGIC_VECTOR(31 DOWNTO 0));
 

end COMPONENT;


COMPONENT ALU_Shifter_Unit is
 Port ( 
     A      : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
     SHAMT  : IN STD_LOGIC_VECTOR(4 DOWNTO 0);
     ALUOp : IN STD_LOGIC_VECTOR(1 DOWNTO 0);
     R      : OUT STD_LOGIC_VECTOR(31 DOWNTO 0)
);

end COMPONENT;


COMPONENT ALU_MUX is
Port (
    LogicalR : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
    ArithR  : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
    CompR    : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
    shiftR    : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
    sel      : IN STD_LOGIC_VECTOR(1 DOWNTO 0);
    R  :  OUT STD_LOGIC_VECTOR(31 DOWNTO 0)

 );
end COMPONENT;


SIGNAL  LogicalR : STD_LOGIC_VECTOR(31  DOWNTO 0);
SIGNAL ArithR  :  STD_LOGIC_VECTOR(31 DOWNTO 0);
 SIGNAL CompR    :  STD_LOGIC_VECTOR(31 DOWNTO 0);
SIGNAL shiftR    :  STD_LOGIC_VECTOR(31 DOWNTO 0);
SIGNAL Carryout: STD_LOGIC;

begin

U_logical : ALU_Logical_Unit 
PORT MAP (
    A => A,
    B => B,
    OP =>  ALUOp(1 DOWNTO 0),
    R => LogicalR);

U_Arith : Arith_Unit 
PORT MAP(
    A => A,
    B  => B,
    C_op => ALUOp(1 DOWNTO 0),
    CO => Carryout,
    OFL => Overflow,
    S => ArithR,
    Z => Zero);
    
    
 U_Comp:   ALU_Comparator_Unit
PORT MAP(
     A_31 => A(31),
    B_31 => B(31),
    S_31 => ArithR(31),
    CO => Carryout,
    ALUOp => ALUOp(1 DOWNTO 0),
      R  => CompR);
    
U_Shift: ALU_Shifter_Unit
 Port Map ( 
     A      => A,
     SHAMT  => SHAMT,
     ALUOp =>ALUOp(1 DOWNTO 0),
     R      => ShiftR);



U_Mux: ALU_MUX
PORT MAP(
    LogicalR  => LogicalR,
    ArithR  => ArithR,
    CompR   =>  CompR,
    shiftR   =>  shiftR,
    sel    =>  ALUOp(3 DOWNTO 2),
    R  => R);



end structural;
