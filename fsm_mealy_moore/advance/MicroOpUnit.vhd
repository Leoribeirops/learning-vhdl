library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity MicroOpUnit is
    Port (
        clk     : in  STD_LOGIC;
        op_sel  : in  STD_LOGIC_VECTOR(1 downto 0); -- 00: sr, 01: sl, 10: and, 11: not
        R1      : in  STD_LOGIC_VECTOR(7 downto 0);
        result  : out STD_LOGIC_VECTOR(7 downto 0)
    );
end MicroOpUnit;

architecture Behavioral of MicroOpUnit is
    constant mask : STD_LOGIC_VECTOR(7 downto 0) := "11110000"; -- usada na operação AND
begin
    process(clk)
    begin
        if rising_edge(clk) then
            case op_sel is
                when "00" =>  -- shift right
                    result <= '0' & R1(7 downto 1);
                when "01" =>  -- shift left
                    result <= R1(6 downto 0) & '0';
                when "10" =>  -- AND com máscara
                    result <= R1 and mask;
                when others =>  -- NOT
                    result <= not R1;
            end case;
        end if;
    end process;
end Behavioral;
