library ieee;
use ieee.std_logic_1164.all;

entity tb_or_gate is
end tb_or_gate;

architecture test of tb_or_gate is
    signal A, B, Y : std_logic;
    component or_gate
        port (A, B : in std_logic; Y : out std_logic);
    end component;

begin
    uut: or_gate port map (A => A, B => B, Y => Y);

    process
    begin
        A <= '0'; B <= '0'; wait for 10 ns;
        A <= '0'; B <= '1'; wait for 10 ns;
        A <= '1'; B <= '0'; wait for 10 ns;
        A <= '1'; B <= '1'; wait for 10 ns;
        wait;
    end process;
end test;
