----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 24.02.2025 19:17:24
-- Design Name: 
-- Module Name: test_env - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- 
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;
-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity test_env is
    Port ( clk : in STD_LOGIC;
           btn : in STD_LOGIC_VECTOR (4 downto 0);
           sw : in STD_LOGIC_VECTOR (15 downto 0);
           led : out STD_LOGIC_VECTOR (15 downto 0);
           an : out STD_LOGIC_VECTOR (7 downto 0);
           cat : out STD_LOGIC_VECTOR (6 downto 0));
end test_env;

architecture Behavioral of test_env is

signal Instruction, PCinc, WD, RD1, RD2, Ext_imm, Ext_func, Ext_sa : STD_LOGIC_VECTOR(31 downto 0);
signal JumpAddress, BranchAddress, ALURes, ALURes1, MemData : STD_LOGIC_VECTOR(31 downto 0);
signal func : STD_LOGIC_VECTOR(5 downto 0);
signal sa: STD_LOGIC_VECTOR(4 downto 0);
signal digits: STD_LOGIC_VECTOR(31 downto 0);
signal en, rst, PCSrc, Zero, Greater, Rez1, Rez2: STD_LOGIC;
-- main controls
signal RegDst, ExtOp, ALUSrc, Branch, BranchGt, Jump, MemWrite, MemtoReg, RegWrite : STD_LOGIC;
signal ALUOp : STD_LOGIC_VECTOR(2 downto 0);

component MPG is
    Port ( clk : in STD_LOGIC;
           btn : in STD_LOGIC;
           en : out STD_LOGIC);
end component;

component SSD is
    Port (clk: in STD_LOGIC;
          digits: in STD_LOGIC_VECTOR(31 downto 0);
          catod: out STD_LOGIC_VECTOR(6 downto 0);
          anod: out STD_LOGIC_VECTOR(7 downto 0)
          );
end component;

component IFetch is
    Port (clk: in std_logic; 
          rst: in std_logic;
          en: in std_logic;
          jAddress: in std_logic_vector(31 downto 0);
          branchAddress: in std_logic_vector(31 downto 0);
          jump: in std_logic;
          PCsrc: in std_logic;
          instruction: out std_logic_vector(31 downto 0);
          PCinc: out std_logic_vector(31 downto 0));
end component;

component IDecode
    Port ( clk : in STD_LOGIC;
           en: in STD_LOGIC;
           Instr : in STD_LOGIC_VECTOR(25 downto 0);
           WD : in STD_LOGIC_VECTOR(31 downto 0);
           RegWrite : in STD_LOGIC;
           RegDst : in STD_LOGIC;
           ExtOp : in STD_LOGIC;
           RD1 : out STD_LOGIC_VECTOR(31 downto 0);
           RD2 : out STD_LOGIC_VECTOR(31 downto 0);
           Ext_Imm : out STD_LOGIC_VECTOR(31 downto 0);
           func : out STD_LOGIC_VECTOR(5 downto 0);
           sa : out STD_LOGIC_VECTOR(4 downto 0));
end component;

component MainControl is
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
end component;

component ExecutionUnit is
    Port ( PCinc : in STD_LOGIC_VECTOR(31 downto 0);
           RD1 : in STD_LOGIC_VECTOR(31 downto 0);
           RD2 : in STD_LOGIC_VECTOR(31 downto 0);
           Ext_Imm : in STD_LOGIC_VECTOR(31 downto 0);
           func : in STD_LOGIC_VECTOR(5 downto 0);
           sa : in STD_LOGIC_VECTOR(4 downto 0);
           ALUSrc : in STD_LOGIC;
           ALUOp : in STD_LOGIC_VECTOR(2 downto 0);
           BranchAddress : out STD_LOGIC_VECTOR(31 downto 0);
           ALURes : out STD_LOGIC_VECTOR(31 downto 0);
           Zero : out STD_LOGIC;
           Greater : out STD_LOGIC);
end component;

component DataMemory
    port ( clk: in STD_LOGIC;
           en: in STD_LOGIC;
           ALUResIn: in STD_LOGIC_VECTOR(31 downto 0);
           RD2: in STD_LOGIC_VECTOR(31 downto 0);
           MemWrite: in STD_LOGIC;
           MemData: out STD_LOGIC_VECTOR(31 downto 0);
           ALUResOut: out STD_LOGIC_VECTOR(31 downto 0));
end component;
    
begin

    --buttons: reset, enable
    monopulse1: MPG port map(clk, btn(0), en);
    monopulse2: MPG port map(clk, btn(1), rst);
    
    -- main unit
    inst_IF: IFetch port map(clk, rst, en, JumpAddress, BranchAddress, Jump, PCSrc, Instruction, PCinc);
    inst_ID: IDecode port map(clk, en, Instruction(25 downto 0), WD, RegWrite, RegDst, ExtOp, RD1, RD2, Ext_imm, func, sa);
    inst_MC: MainControl port map(Instruction(31 downto 26), ALUOp, RegDst, ExtOp, ALUSrc, Branch, BranchGt, Jump, MemWrite, MemtoReg, RegWrite);
    inst_EX: ExecutionUnit port map(PCinc, RD1, RD2, Ext_imm, func, sa, ALUSrc, ALUOp, BranchAddress, ALURes, Zero, Greater);
    inst_MEM: DataMemory port map(clk, en, ALURes, RD2, MemWrite, MemData, ALURes1);
    
    with MemtoReg select
        WD <= MemData when '1',
              ALURes1 when '0',
              (others => 'X') when others;
              
    -- branch control
    Rez1 <= Zero and Branch;
    Rez2 <= Greater and BranchGt;
    PCSrc <= Rez1 or Rez2;
    JumpAddress  <= PCinc(31 downto 28) & "00" & Instruction(25 downto 0);
    -- summation of results
    Ext_func <= "00000000000000000000000000" & func;
    Ext_sa <=   "000000000000000000000000000" & sa;
    
    -- SSD display MUX
    with sw(7 downto 5) select
    digits <= Instruction when "000",
              PCinc when "001",
              RD1 when "010",
              RD2 when "011",
              Ext_Imm when "100",
              ALURes when "101",
              MemData when "110",
              WD when "111",
              (others => 'X') when others;
              
    SevenSegmentDisplay: SSD port map(clk, digits, cat, an);  
            
   
    led(10 downto 0) <= ALUOp & RegDst & ExtOp & ALUSrc & Branch & Jump & MemWrite & MemtoReg & RegWrite;
  
end Behavioral;