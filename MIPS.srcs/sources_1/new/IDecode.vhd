----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 31.03.2025 18:20:22
-- Design Name: 
-- Module Name: IDecode - Behavioral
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

entity IDecode is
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
end IDecode;
  
architecture Behavioral of IDecode is
  type reg_array is array(0 to 31) of STD_LOGIC_VECTOR(31 downto 0);
  signal reg_file : reg_array := (
    X"00000000",
    X"00000000",
    X"00000000",
    X"00000000",
    X"00000000",
    X"00000000", --X"00000011"
    X"00000000", --X"00000101"
    others => X"00000000"
  );
  signal WriteAddress: STD_LOGIC_VECTOR(4 downto 0);
  
begin
  -- RegFile write
  with RegDst select
    WriteAddress <= Instr(15 downto 11) when '1',  -- rd
                   Instr(20 downto 16) when '0',  -- rt
                   (others => 'X') when others; -- unknown

  process(clk)
  begin
    if rising_edge(clk) then
      if en = '1' and RegWrite = '1' then
        reg_file(conv_integer(WriteAddress)) <= WD;
      end if;
    end if;
    
    func <= Instr(5 downto 0);
    sa <= Instr(10 downto 6);
  end process;
  
  process(clk, ExtOp)
  begin
       if ExtOp = '1' then --adaugat
            if Instr(15) = '0' then
                Ext_Imm <= x"0000" & Instr(15 downto 0);
            else
                Ext_Imm <= x"1111" & Instr(15 downto 0);
            end if;
       else 
            Ext_Imm <= x"0000" & Instr(15 downto 0);
       end if; --adaugat
  end process;
  
    RD1 <= reg_file(conv_integer(Instr(25 downto 21)));
    RD2 <= reg_file(conv_integer(Instr(20 downto 16)));

end Behavioral;