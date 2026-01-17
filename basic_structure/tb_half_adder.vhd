library ieee;
use ieee.std_logic_1164.all;

entity tb_half_adder is
end tb_half_adder;

architecture test of tb_half_adder is
    signal A, B, S, C : std_logic;
    component half_adder
        port (A, B : in std_logic; S : out std_logic; C : out std_logic);
    end component;

begin
    uut: half_adder port map (A => A, B => B, S => S, C => C);

    process
    begin
        A <= '0'; B <= '0'; wait for 10 ns;
        A <= '0'; B <= '1'; wait for 10 ns;
        A <= '1'; B <= '0'; wait for 10 ns;
        A <= '1'; B <= '1'; wait for 10 ns;
        wait;
    end process;
end test;
