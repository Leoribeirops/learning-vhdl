library ieee;
use ieee.std_logic_1164.all;

entity tb_not_gate is
end tb_not_gate;

architecture test of tb_not_gate is
    signal A, Y : std_logic;
    component not_gate
        port (A : in std_logic; Y : out std_logic);
    end component;

begin
    uut: not_gate port map (A => A, Y => Y);

    process
    begin
        A <= '0'; wait for 10 ns;
        A <= '1'; wait for 10 ns;
        wait;
    end process;
end test;
