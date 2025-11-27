----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 10.03.2025 19:37:39
-- Design Name: 
-- Module Name: RAM - Behavioral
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

entity DataMemory is
    port ( clk: in STD_LOGIC;
           en: in STD_LOGIC;
           ALUResIn: in STD_LOGIC_VECTOR(31 downto 0);
           RD2: in STD_LOGIC_VECTOR(31 downto 0);
           MemWrite: in STD_LOGIC;
           MemData: out STD_LOGIC_VECTOR(31 downto 0);
           ALUResOut: out STD_LOGIC_VECTOR(31 downto 0));
end DataMemory;

architecture Behavioral of DataMemory is

type tRAM is array(0 to 255) of std_logic_vector(31 downto 0);
signal RAM: tRAM := (
    x"00000000",
    x"00000000",
    x"00000000",
    x"00000000",
    x"00000000",
    x"00000000",
    x"00000000",
    others => x"00000000");

begin
    --Citire asincrona
    MemData <= RAM(conv_integer(ALUResIn));
    ALUResOut <= ALUResIn;
    
    --Scriere sincrona
    write: process(clk)
    begin
        if rising_edge(clk) then
            if en = '1' then
                if MemWrite = '1' then
                    RAM(conv_integer(ALUResIn)) <= RD2;
                end if;
            end if;
        end if;
    end process;

end Behavioral;