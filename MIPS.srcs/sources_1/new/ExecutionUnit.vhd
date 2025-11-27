----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 07.04.2025 19:01:09
-- Design Name: 
-- Module Name: ExecutionUnit - Behavioral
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

entity ExecutionUnit is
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
           Greater: out STD_LOGIC);
end ExecutionUnit;

architecture Behavioral of ExecutionUnit is

signal ALUIn2: STD_LOGIC_VECTOR(31 downto 0);
signal ALUCtrl: STD_LOGIC_VECTOR(2 downto 0);
signal Result: STD_LOGIC_VECTOR(31 downto 0);

begin

    -- MUX ALUSrc
    with ALUSrc select
        ALUIn2 <= RD2 when '0',
                  Ext_Imm when '1',
                  (others => 'X') when others;
    
    -- ALU Control
    process(ALUOp, func)
    begin
        case ALUOp is
            when "000" => -- R-type
                case func is
                    when "100000" => ALUCtrl <= "000"; -- ADD
                    when "100010" => ALUCtrl <= "001"; -- SUB
                    when "000000" => ALUCtrl <= "010"; -- SLL
                    when "000010" => ALUCtrl <= "011"; -- SRL
                    when "100100" => ALUCtrl <= "100"; -- AND
                    when "100101" => ALUCtrl <= "101"; -- OR
                    when "100110" => ALUCtrl <= "110"; -- XOR
                    when "101010" => ALUCtrl <= "111"; -- SLT
                    when others   => ALUCtrl <= (others => 'X');
                end case;
            when "001" => ALUCtrl <= "000"; -- ADDI, LW, SW
            when "010" => ALUCtrl <= "001"; -- SUBI, BEQ, BGTZ
            when "101" => ALUCtrl <= "100"; -- ANDI
            when "110" => ALUCtrl <= "101"; -- ORI
            when "111" => ALUCtrl <= "111"; -- SLTI
            when others => ALUCtrl <= (others => 'X');
        end case;
    end process;

    -- ALU
    process(ALUCtrl, RD1, ALUIn2, sa)
    begin
        case ALUCtrl is
            when "000" => -- ADD
                Result <= RD1 + ALUIn2;
            when "001" => -- SUB
                Result <= RD1 - ALUIn2;
            when "010" => -- SLL
                Result <= to_stdlogicvector(to_bitvector(ALUIn2) sll CONV_INTEGER(sa));
            when "011" => -- SRL
                Result <= to_stdlogicvector(to_bitvector(ALUIn2) srl CONV_INTEGER(sa));
            when "100" => -- AND
                Result <= RD1 and ALUIn2;
            when "101" => -- OR
                Result <= RD1 or ALUIn2;
            when "110" => -- XOR
                Result <= RD1 xor ALUIn2;
            when "111" => -- SLT
                Result <= (others => '0');
                if RD1 < ALUIn2 then
                    Result(0) <= '1';
                end if;
            when others =>
                Result <= (others => 'X');
        end case;
    end process;

    -- Ie?iri
    ALURes <= Result;
    Zero <= '1' when Result = x"00000000" else '0';
    Greater <= '1' when Result > 0 else '0';
    
    -- Branch address: PC + (Ext_Imm << 2)
    BranchAddress <= PCinc + Ext_Imm(31 downto 0);

end Behavioral;