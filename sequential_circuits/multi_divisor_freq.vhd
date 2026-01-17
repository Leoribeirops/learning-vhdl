library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity multi_divisor_freq is
    Port (
        clk  : in  std_logic;
        rst  : in  std_logic;
        f2   : out std_logic;
        f4   : out std_logic;
        f8   : out std_logic;
        f16  : out std_logic
    );
end multi_divisor_freq;

architecture Behavioral of multi_divisor_freq is
    signal count : unsigned(3 downto 0) := (others => '0');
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

    -- Cada bit do contador fornece uma frequência dividida
    f2  <= count(0);
    f4  <= count(1);
    f8  <= count(2);
    f16 <= count(3);

end Behavioral;
