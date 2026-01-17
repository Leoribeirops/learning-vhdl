library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity BitManipUnit is
    Port (
        clk    : in  STD_LOGIC;
        start  : in  STD_LOGIC;
        R0_in  : in  STD_LOGIC_VECTOR(7 downto 0);
        Rx_in  : in  STD_LOGIC_VECTOR(15 downto 0);
        R0_out : out STD_LOGIC_VECTOR(7 downto 0);
        Rx_out : out STD_LOGIC_VECTOR(15 downto 0)
    );
end BitManipUnit;

architecture Behavioral of BitManipUnit is
    signal R0_reg : STD_LOGIC_VECTOR(7 downto 0);
    signal Rx_reg : STD_LOGIC_VECTOR(15 downto 0);
begin
    process(clk)
    begin
        if rising_edge(clk) then
            if start = '1' then
                -- a) R0(7:4) ← Rx(15:12)
                R0_reg(7 downto 4) <= Rx_in(15 downto 12);
                R0_reg(3 downto 0) <= R0_in(3 downto 0);

                -- b) Rx(3:0) ← R0(3:0)
                Rx_reg(15 downto 4) <= Rx_in(15 downto 4); -- preserva os bits 15:4
                Rx_reg(3 downto 0)  <= R0_in(3 downto 0);

                -- c) R0 ← R0 + 1
                R0_reg <= std_logic_vector(unsigned(R0_reg) + 1);
            end if;
        end if;
    end process;

    -- Saídas
    R0_out <= R0_reg;
    Rx_out <= Rx_reg;

end Behavioral;
