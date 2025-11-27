library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity MainControl is
  Port (instr: in STD_LOGIC_VECTOR(5 downto 0);
        AluOp: out STD_LOGIC_VECTOR(2 downto 0);
        RegDst: out STD_LOGIC; 
        ExtOp: out STD_LOGIC; 
        ALUSrc: out STD_LOGIC;
        Branch: out STD_LOGIC;
        BranchGt: out STD_LOGIC; 
        Jump: out STD_LOGIC; 
        MemWrite: out STD_LOGIC; 
        MemtoReg: out STD_LOGIC;  
        RegWrite: out STD_LOGIC);
end MainControl;

architecture Behavioral of MainControl is
begin
    process(instr)
        -- Variables declared and initialized with :=
        variable RegDstVar : STD_LOGIC := '0';
        variable ExtOpVar : STD_LOGIC := '0';
        variable ALUSrcVar : STD_LOGIC := '0';
        variable BranchVar : STD_LOGIC := '0';
        variable BranchGtVar : STD_LOGIC := '0';
        variable JumpVar : STD_LOGIC := '0';
        variable MemWriteVar : STD_LOGIC := '0';
        variable MemtoRegVar : STD_LOGIC := '0';
        variable RegWriteVar : STD_LOGIC := '0';
        variable AluOpVar : STD_LOGIC_VECTOR(2 downto 0) := "000";
    begin
        -- Reinitialize variables at start of process
        RegDstVar := '0';
        ExtOpVar := '0';
        ALUSrcVar := '0';
        BranchVar := '0';
        BranchGtVar := '0';
        JumpVar := '0';
        MemWriteVar := '0';
        MemtoRegVar := '0';
        RegWriteVar := '0';
        AluOpVar := "000";
        
        case instr is
            when "000000" =>  -- R-Type (ADD, SLT)
                RegDstVar := '1';
                RegWriteVar := '1';
                AluOpVar := "000";
            
            when "100011" =>  -- LW
                ExtOpVar := '1';
                ALUSrcVar := '1';
                MemtoRegVar := '1';
                RegWriteVar := '1';
                AluOpVar := "001";
            
            when "101011" =>  -- SW
                ExtOpVar := '1';
                ALUSrcVar := '1';
                MemWriteVar := '1';
                AluOpVar := "001";
            
            when "001000" =>  -- ADDI
                ExtOpVar := '1';
                ALUSrcVar := '1';
                RegWriteVar := '1';
                AluOpVar := "001";
            
            when "000100" =>  -- BEQ
                ExtOpVar := '1';
                BranchVar := '1';
                AluOpVar := "010";
            
            when "000101" =>  -- BNE
                ExtOpVar := '1';
                BranchVar := '1';
                AluOpVar := "010";
            
            when "001100" =>  -- ANDI
                ALUSrcVar := '1';
                RegWriteVar := '1';
                AluOpVar := "101";
            
            when "000010" =>  -- JUMP (J)
                JumpVar := '1';
                AluOpVar := "000";
            
            when "101010" =>  -- SLT (set less than)
                RegDstVar := '1';
                RegWriteVar := '1';
                AluOpVar := "111";
            
            when others =>
                null;
        end case;
        
        -- Assign variables to outputs
        RegDst <= RegDstVar;
        ExtOp <= ExtOpVar;
        ALUSrc <= ALUSrcVar;
        Branch <= BranchVar;
        BranchGt <= BranchGtVar;
        Jump <= JumpVar;
        MemWrite <= MemWriteVar;
        MemtoReg <= MemtoRegVar;
        RegWrite <= RegWriteVar;
        AluOp <= AluOpVar;
    end process;
end Behavioral;