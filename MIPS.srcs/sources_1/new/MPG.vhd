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

entity MPG is
    Port ( clk : in STD_LOGIC;
           btn : in STD_LOGIC;
           en : out STD_LOGIC);
end MPG;

architecture Behavioral of MPG is

signal cnt_int: std_logic_vector(15 downto 0) := "0000000000000000";
signal Q1, Q2, Q3: std_logic := '0';

begin
    en <= Q2 and (not Q3);

    process(clk)
    begin
        if rising_edge(clk) then
            if cnt_int = "1111111111111111" then
                Q1 <= btn;
            end if;
            cnt_int <= cnt_int + 1;
        end if;
    end process;

    process(clk)
    begin
        if rising_edge(clk) then
            Q2 <= Q1;
            Q3 <= Q2;
        end if;
    end process;
end Behavioral;