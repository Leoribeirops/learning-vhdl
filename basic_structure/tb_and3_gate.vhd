library ieee;
use ieee.std_logic_1164.all;

entity tb_and3_gate is
end tb_and3_gate;

architecture test of tb_and3_gate is
    signal A, B, C, Y : std_logic;
    component and3_gate
        port (A, B, C : in std_logic; Y : out std_logic);
    end component;

begin
    uut: and3_gate port map (A => A, B => B, C => C, Y => Y);

    process
    begin
        A <= '0'; B <= '0'; C <= '0'; wait for 10 ns;
        A <= '0'; B <= '0'; C <= '1'; wait for 10 ns;
        A <= '0'; B <= '1'; C <= '0'; wait for 10 ns;
        A <= '0'; B <= '1'; C <= '1'; wait for 10 ns;
        A <= '1'; B <= '0'; C <= '0'; wait for 10 ns;
        A <= '1'; B <= '0'; C <= '1'; wait for 10 ns;
        A <= '1'; B <= '1'; C <= '0'; wait for 10 ns;
        A <= '1'; B <= '1'; C <= '1'; wait for 10 ns;
        wait;
    end process;
end test;
