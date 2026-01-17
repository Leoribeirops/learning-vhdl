library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity dff is
    Port (
        clk : in std_logic;
        rst : in std_logic;
        d   : in std_logic;
        q   : out std_logic
    );
end dff;

architecture Behavioral of dff is
    signal q_reg : std_logic := '0';
begin
    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                q_reg <= '0';
            else
                q_reg <= d;
            end if;
        end if;
    end process;
    q <= q_reg;
end Behavioral;
