library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity gerador_sinal_duas_janelas is
    Port (
        clk : in  std_logic;
        rst : in  std_logic;
        q   : out std_logic
    );
end gerador_sinal_duas_janelas;

architecture Behavioral of gerador_sinal_duas_janelas is
    signal count : unsigned(3 downto 0) := (others => '0');
    signal q_reg : std_logic := '0';
begin

    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                count  <= (others => '0');
                q_reg  <= '0';
            else
                count <= count + 1;

                if count = "0101" then       -- count = 5
                    q_reg <= '1';
                elsif count = "1111" then    -- count = 15
                    q_reg <= '0';
                end if;
            end if;
        end if;
    end process;

    q <= q_reg;

end Behavioral;
