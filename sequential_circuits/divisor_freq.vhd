library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity divisor_freq is
    Port (
        clk     : in  std_logic;
        rst     : in  std_logic;
        div2N   : out std_logic
    );
end divisor_freq;

architecture Behavioral of divisor_freq is
    signal count : unsigned(2 downto 0) := (others => '0');
begin
    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                count <= (others => '0');
            else
                count <= count + 1;
            end if;
        end if;
    end process;

    -- Saída é o MSB (bit 2)
    div2N <= count(2);
end Behavioral;
