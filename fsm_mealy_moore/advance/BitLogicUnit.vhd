library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity BitLogicUnit is
    Port (
        clk     : in  STD_LOGIC;
        enable  : in  STD_LOGIC;
        op_sel  : in  STD_LOGIC_VECTOR(2 downto 0);
        R0      : in  STD_LOGIC_VECTOR(7 downto 0);
        R1      : in  STD_LOGIC_VECTOR(15 downto 0);
        Rx      : in  STD_LOGIC_VECTOR(15 downto 0);
        R0_out  : out STD_LOGIC_VECTOR(7 downto 0);
        R1_out  : out STD_LOGIC_VECTOR(15 downto 0);
        Rx_out  : out STD_LOGIC_VECTOR(15 downto 0)
    );
end BitLogicUnit;

architecture Behavioral of BitLogicUnit is
    signal reg_R0, reg_R1, reg_Rx : STD_LOGIC_VECTOR(15 downto 0); -- saída registradas
begin
    process(clk)
    begin
        if rising_edge(clk) then
            if enable = '1' then
                case op_sel is
                    when "000" =>  -- limpar MSB de R0
                        reg_R0(7 downto 0)  <= R0 and "00001111";
                        reg_R1 <= R1;
                        reg_Rx <= Rx;

                    when "001" =>  -- setar 3 LSBs de R1
                        reg_R0(7 downto 0)  <= R0;
                        reg_R1 <= R1 or "0000000000000111";
                        reg_Rx <= Rx;

                    when "010" =>  -- limpar 8 LSBs de Rx
                        reg_R0(7 downto 0)  <= R0;
                        reg_R1 <= R1;
                        reg_Rx <= Rx and "1111111100000000";

                    when "011" =>  -- setar bits ímpares de R1
                        reg_R0(7 downto 0)  <= R0;
                        reg_R1 <= R1 or "0101010101010101";
                        reg_Rx <= Rx;

                    when "100" =>  -- complementar bits pares de Rx
                        reg_R0(7 downto 0)  <= R0;
                        reg_R1 <= R1;
                        reg_Rx <= Rx xor "1010101010101010";

                    when others =>
                        reg_R0(7 downto 0)  <= R0;
                        reg_R1 <= R1;
                        reg_Rx <= Rx;
                end case;
            end if;
        end if;
    end process;

    R0_out <= reg_R0(7 downto 0);
    R1_out <= reg_R1;
    Rx_out <= reg_Rx;
end Behavioral;
