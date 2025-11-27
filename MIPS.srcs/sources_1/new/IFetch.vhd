----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 24.03.2025 18:34:26
-- Design Name: 
-- Module Name: IFetch - Behavioral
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
use IEEE.std_logic_unsigned.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity IFetch is
    Port (clk: in std_logic; 
          rst: in std_logic;
          en: in std_logic;
          jAddress: in std_logic_vector(31 downto 0);
          branchAddress: in std_logic_vector(31 downto 0);
          jump: in std_logic;
          PCsrc: in std_logic;
          instruction: out std_logic_vector(31 downto 0);
          PCinc: out std_logic_vector(31 downto 0));
end IFetch;

architecture Behavioral of IFetch is

type tROM is array(0 to 255) of STD_LOGIC_VECTOR(31 downto 0);
signal ROM: tROM := (
    X"8C080001", -- [0] lw $t0,1       ; counter = 1
    X"8C090000", -- [1] lw $t1,0       ; sum = 0
    X"8C0A0000", -- [2] lw $t2,0       ; (unused)
    X"01284820", -- [3] add $t1,$t1,$t0 ; LOOP START: sum += counter
    X"21080001", -- [4] addi $t0,$t0,1 ; counter++
    X"8C0B0007", -- [5] lw $t3,7       ; Load comparison value (7)
    X"010B082A", -- [6] slt $at,$t0,$t3 ; at = (counter <= 7) [since we compare before increment]
    X"1420FFFB", -- [7] bne $at,$zero,-5 ; Jump to [3] if counter <= 7
    X"312C0001", -- [8] andi $t4,$t1,1 ; Check if sum is odd/even
    X"11800004", -- [9] beq $t4,$zero,ev ; Jump if even
    X"8C0D0001", -- [10] lw $t5,1      ; Odd case
    X"AC0D0004", -- [11] sw $t5,4      ; Store 1
    X"0800000F", -- [12] j over        ; Jump to end
    X"8C0D0000", -- [13] lw $t5,0      ; Even case
    X"AC0D0004", -- [14] sw $t5,4      ; Store 0
    X"8C02000A", -- [15] lw $v0,10     ; (over) Final instruction
    others => X"00000000"
);

signal addFour: std_logic_vector(31 downto 0);
signal valReg: std_logic_vector(31 downto 0);
signal valBranch: std_logic_vector(31 downto 0);
signal valJump: std_logic_vector(31 downto 0);

begin
    process(clk, rst)
    begin
        if rst = '1' then
            valReg <= x"00000000";
        elsif rising_edge(clk) then
            if en = '1' then
                valReg <= valJump;
            end if;
        end if;
        
        addFour <= valReg + 1;
        PCinc <= valReg + 1;
        
        if PCsrc = '1' then
            valBranch <= branchAddress;
        else
            valBranch <= addFour;
        end if;
        
        if jump = '1' then
            valJump <= jAddress;
        else
            valJump <= valBranch;
        end if;
    end process;
    
    instruction <= ROM(conv_integer(valReg));
end Behavioral;