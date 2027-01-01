library IEEE;
use IEEE.STD_LOGIC_1164.ALL;


entity Control_Unit is
 Port (
    Clock : in STD_LOGIC;
    Reset : in STD_LOGIC;
    Opcode : in STD_LOGIC_VECTOR(5 downto 0);
    Funct : in STD_LOGIC_VECTOR(5 downto 0);
    done: in STD_LOGIC;

    PcWrite : out STD_LOGIC;
    PCWriteCond : out STD_LOGIC;
    IorD: out STD_LOGIC;
    MemWrite : out STD_LOGIC;
    IRWrite : out STD_LOGIC;
    Register_destination : out STD_LOGIC;
    MemtoReg : out STD_LOGIC_vector(2 downto 0);
    HalfWord : out STD_LOGIC;
    RegWrite : out STD_LOGIC;
    ALUSrcA : out STD_LOGIC_vector(1 downto 0);
    ALUSrcB : out STD_LOGIC_vector(1 downto 0);
    ShamtSrc : out STD_LOGIC;
    PCSource : out STD_LOGIC_vector(1 downto 0);
    ALUOp : out STD_LOGIC_vector(1 downto 0);
    Mult_rst : out STD_LOGIC;
    Enable_High : out STD_LOGIC;
    Enable_Low : out STD_LOGIC  

  );
end Control_Unit;

architecture Behavioral of Control_Unit is


type States is (
    S_Fetch_Wait, S_Fetch, S_Decode, S_Execute_I, S_Writeback_I, S_Execute_R, S_Execute_Shift, 
    S_Execute_Shift_Variable, S_Writeback_R, S_Branch, S_Jump, S_Jump_Register,
    S_Address, S_Memory_Wait, S_Memory_Read, S_Memory_Write, S_Writeback_Load, S_Writeback_Load_Half,
    S_Writeback_LUI, S_Execute_CLO, S_Writeback_CLO, S_Multiply,
    S_Writeback_HIGHLOW, S_Writeback_HIGH, S_Writeback_LOW);


    Signal pr_state : States;
    Signal nx_state : States;

    Constant OPCODE_RTYPE : STD_LOGIC_VECTOR(5 downto 0) := "000000";
    Constant OPCODE_J : STD_LOGIC_VECTOR(5 downto 0) := "000010";
    Constant OPCODE_BNE : STD_LOGIC_VECTOR(5 downto 0) := "000101";
    Constant OPCODE_ADDI : STD_LOGIC_VECTOR(5 downto 0) := "001000";
    Constant OPCODE_SLTI : STD_LOGIC_VECTOR(5 downto 0) := "001010";
    Constant OPCODE_ORI : STD_LOGIC_VECTOR(5 downto 0) := "001101";
    Constant OPCODE_LUI : STD_LOGIC_VECTOR(5 downto 0) := "001111";
    Constant OPCODE_SPECIAL2 : STD_LOGIC_VECTOR(5 downto 0) := "011100";
    Constant OPCODE_LH : STD_LOGIC_VECTOR(5 downto 0) := "100001";
    Constant OPCODE_LW : STD_LOGIC_VECTOR(5 downto 0) := "100011";
    Constant OPCODE_SW : STD_LOGIC_VECTOR(5 downto 0) := "101011";


    Constant FUNCT_SLL : STD_LOGIC_VECTOR(5 downto 0) := "000000";
    Constant FUNCT_SRA : STD_LOGIC_VECTOR(5 downto 0) := "000011";
    Constant FUNCT_SLLV : STD_LOGIC_VECTOR(5 downto 0) := "000100";
    Constant FUNCT_JR : STD_LOGIC_VECTOR(5 downto 0) := "001000";
    Constant FUNCT_MFHI : STD_LOGIC_VECTOR(5 downto 0) := "010000";
    Constant FUNCT_MFLO : STD_LOGIC_VECTOR(5 downto 0) := "010010";
    Constant FUNCT_MULTU : STD_LOGIC_VECTOR(5 downto 0) := "011001";
    Constant FUNCT_CLO : STD_LOGIC_VECTOR(5 downto 0) := "100001";

begin


--Sate Register
process(Clock, Reset)
begin
    if Reset = '1' then
        pr_state <= S_Fetch_Wait;
    elsif (Clock'event and Clock = '1') then
        pr_state <= nx_state;
    end if;
end process;

--Next State Function
Next_State_Function : process(pr_state, Opcode, Funct, done)
begin
nx_state <= S_Fetch_Wait;
case pr_state is
When S_Fetch_Wait =>
    nx_state <= S_Fetch;
    when S_Fetch =>
        nx_state <= S_Decode;
        
    when S_Decode =>
        if (Opcode = OPCODE_ADDI) or (Opcode = OPCODE_SLTI) or (Opcode = OPCODE_ORI) then
            nx_state <= S_Execute_I;

        elsif (Opcode = OPCODE_LUI) then
            nx_state <= S_Writeback_LUI;

        elsif (Opcode = OPCODE_LW) or (Opcode = OPCODE_LH) or (Opcode = OPCODE_SW) then
            nx_state <= S_Address;

        elsif (Opcode = OPCODE_J) then
            nx_state <= S_Jump;

        elsif (Opcode = OPCODE_BNE) then
            nx_state <= S_Branch;

        elsif (Opcode = OPCODE_SPECIAL2 and Funct = FUNCT_CLO) then
            nx_state <= S_Execute_CLO;

        elsif (Opcode = OPCODE_RTYPE) then

            if (Funct = FUNCT_JR) then
                nx_state <= S_Jump_Register;

            elsif (Funct = FUNCT_MULTU) then
                nx_state <= S_Multiply;

            elsif (Funct = FUNCT_MFHI) then
                nx_state <= S_Writeback_HIGH;

            elsif (Funct = FUNCT_MFLO) then
                nx_state <= S_Writeback_LOW;

            elsif (Funct = FUNCT_SLL or Funct = FUNCT_SRA) then
                nx_state <= S_Execute_Shift;

            elsif (Funct = FUNCT_SLLV) then
                nx_state <= S_Execute_Shift_Variable;

            else
                nx_state <= S_Execute_R;
            end if;

        else
            nx_state <= S_Fetch_Wait;
        end if;


when S_Execute_I =>
    nx_state <= S_Writeback_I;

when S_Writeback_I =>
    nx_state <= S_Fetch_Wait;

when S_Execute_R =>
    nx_state <= S_Writeback_R;

when S_Execute_Shift =>
    nx_state <= S_Writeback_R;

when S_Execute_Shift_Variable =>
    nx_state <= S_Writeback_R;

when S_Writeback_R =>
    nx_state <= S_Fetch_Wait;

when S_Branch =>
    nx_state <= S_Fetch_Wait;

when S_Jump =>
    nx_state <= S_Fetch_Wait;

when S_Jump_Register =>
    nx_state <= S_Fetch_Wait;


--Memory address shared by LW, LH, and SW
when S_Address =>
    if (Opcode = OPCODE_SW) then
        nx_state <= S_Memory_Write;
    else
       nx_state <= S_Memory_Wait;
    end if; 

When S_Memory_Wait =>
 nx_state <= S_Memory_Read;
    --load write back differs only in how the returned word is formatted

when S_Memory_Read =>
    if (Opcode = OPCODE_LH) then
        nx_state <= S_Writeback_Load_Half;
    else
        nx_state <= S_Writeback_Load;
    end if;


when S_Memory_Write =>
    nx_state <= S_Fetch_Wait;


when S_Writeback_Load =>
    nx_state <= S_Fetch_Wait;

when S_Writeback_Load_Half =>
    nx_state <= S_Fetch_Wait;

when S_Writeback_LUI =>
    nx_state <= S_Fetch_Wait;

when S_Execute_CLO =>  
    nx_state <= S_Writeback_CLO;

when S_Writeback_CLO =>
    nx_state <= S_Fetch_Wait;


    --The multiplier is released here and the FSM waits in this state until it raises done

    When S_Multiply =>
        if (done = '1') then
            nx_state <= S_Writeback_HIGHLOW;
        else
            nx_state <= S_Multiply;
        end if;

    when S_Writeback_HIGHLOW =>
        nx_state <= S_Fetch_Wait;

    when S_Writeback_HIGH =>
        nx_state <= S_Fetch_Wait;

    when S_Writeback_LOW =>
        nx_state <= S_Fetch_Wait;

        end case;
        end process;


        --Output Function

        Output_Function : process (pr_state)
        begin
            -- default value assignment 
            PCWrite <= '0';
            PCWriteCond <= '0';
            IorD  <= '0';
            MemWrite <= '0';
            IRWrite  <= '0';
            Register_destination <= '0';
            MemtoReg <= "000";
            HalfWord <= '0';
            RegWrite <= '0';
            ALUSrcA  <= "00";
            ALUSrcB  <= "00";
            ShamtSrc <= '0';
            PCSource <= "00";
            ALUOp    <= "00";
            Enable_High <= '0';
            Enable_Low <= '0';


        --MULTU starts from S0 no matter what ran before it
            Mult_rst <= '1';


            case pr_state is

            --Instruction fetch
                When S_Fetch_Wait =>
                    IorD <= '0';
                    ALUSrcA <= "00";
                    ALUOp <= "00";
                    PCSource <= "00";
                    
                when S_Fetch =>
                    IorD <= '0';
                    IRWrite <= '1';
                     --PC
                    ALUSrcA <= "00";
                    --the constant 4
                    ALUSrcB <= "01";
                     --forced ADD 
                    ALUOp <= "00";
                    --ALU result
                    PCSource <= "00"; 
                    PCWrite <= '1';

                --Instruction decode and register fetch

                when S_Decode =>
                --PC
                    ALUSrcA <= "00"; 
                --branch offset
                    ALUSrcB <= "11";
                --forced ADD 
                    ALUOp   <= "00"; 



            --I type execution
                when S_Execute_I =>
                    --A
                    ALUSrcA <= "01"; 
                    --extended immediate
                    ALUSrcB <= "10"; 
                    --decoded by ALU_Control
                    ALUOp   <= "10";



            --I type write back
                when S_Writeback_I =>
                    --rt
                    Register_destination <= '0'; 
                    --ALUOut
                    MemtoReg <= "000"; 
                    RegWrite <= '1';


            --R type execution
                when S_Execute_R =>
                    --A, which holds GPR[rs]
                    ALUSrcA <= "01"; 
                    --B, which holds GPR[rt]
                    ALUSrcB <= "00"; 
                    --decoded by ALU_Control
                    ALUOp   <= "10";


            --Shift by a constant
                when S_Execute_Shift =>
                    --B, which holds GPR[rt]
                    ALUSrcA <= "10"; 
                    --unused by the shifter
                    ALUSrcB <= "00"; 
                    --Instruction(10 downto 6)
                    ShamtSrc <= '0'; 
                    ALUOp    <= "10";


            --Shift by a register 
                when S_Execute_Shift_Variable =>
                    --B, which holds GPR[rt]
                    ALUSrcA <= "10"; 
                    --unused by the shifter
                    ALUSrcB <= "00"; 
                    --A(4 downto 0)
                    ShamtSrc <= '1'; 
                    ALUOp    <= "10";


            --R type write back
                when S_Writeback_R =>
                    --rd
                    Register_destination <= '1'; 
                    --ALUOut
                    MemtoReg <= "000"; 
                    RegWrite <= '1';    


            --Branch completion
                when S_Branch =>
                    --A
                    ALUSrcA     <= "01"; 
                    --B
                    ALUSrcB     <= "00"; 
                    --forced SUB
                    ALUOp       <= "01"; 
                    --ALUOut, the branch target
                    PCSource    <= "01"; 
                    PCWriteCond <= '1';





            --Jump completion
                when S_Jump =>
                    --jump address
                    PCSource <= "10"; 
                    PCWrite  <= '1';


            
            --Jump register completion
                when S_Jump_Register =>
                    --A
                    PCSource <= "11"; 
                    PCWrite  <= '1';


            
            --Memory address computation
                when S_Address =>
                    --A, the base register
                    ALUSrcA <= "01"; 
                    --the sign extended offset
                    ALUSrcB <= "10"; 
                    --forced ADD
                    ALUOp   <= "00";



            --Memory access- read of LW and LH
            
            When S_Memory_Wait =>
                    IorD <= '1';
                    ALUSrcA <= "01";
                    ALUSrcB <= "10";
                    ALUOp <= "00";

                when S_Memory_Read =>
                    IorD    <= '1'; 
                    ALUSrcA <= "01"; 
                    ALUSrcB <= "10"; 
                    ALUOp   <= "00";



            --Memory access- write of SW
                when S_Memory_Write =>
                    IorD     <= '1'; 
                    MemWrite <= '1'; 
                    ALUSrcA  <= "01"; 
                    ALUSrcB  <= "10"; 
                    ALUOp    <= "00";



            --Memory read completion LW

                when S_Writeback_Load =>
                    --rt
                    Register_destination <= '0'; 
                    --coming back from memory
                    MemtoReg <= "001"; 
                    --full word
                    HalfWord <= '0'; 
                    RegWrite <= '1';    
                    ALUSrcA  <= "01"; 
                    ALUSrcB  <= "10"; 
                    ALUOp    <= "00";


            --Memory read completion LH
                when S_Writeback_Load_Half =>
                    --rt
                    Register_destination <= '0'; 
                    --coming back from memory
                    MemtoReg <= "001"; 
                    --one halfword, sign extended
                    HalfWord <= '1'; 
                    RegWrite <= '1';    
                    ALUSrcA  <= "01"; 
                    ALUSrcB  <= "10"; 
                    ALUOp    <= "00";



            --Load upper immediate     
            
                when S_Writeback_LUI =>
                    --rt
                    Register_destination <= '0'; 
                    --the upper immediate
                    MemtoReg <= "011"; 
                    RegWrite <= '1';



            --CLO execution
                when S_Execute_CLO =>null;


            --CLO write back
                when S_Writeback_CLO =>
                    --rd
                    Register_destination <= '1'; 
                    --the CLO unit
                    MemtoReg <= "010"; 
                    RegWrite <= '1';




            --MULTU
                when S_Multiply =>
                    Mult_rst <= '0';


            --MULTU write back
                when S_Writeback_HIGHLOW =>
                    Mult_rst <= '0'; 
                    Enable_High <= '1'; 
                    Enable_Low <= '1';


            --MFHI
                when S_Writeback_HIGH =>
                    --rd
                    Register_destination <= '1'; 
                    --HI
                    MemtoReg <= "100"; 
                    RegWrite <= '1';


            --MFLO
                when S_Writeback_LOW =>
                    --rd
                    Register_destination <= '1'; 
                    --LO
                    MemtoReg <= "101"; 
                    RegWrite <= '1';

            end case;

            end process;





end Behavioral;
