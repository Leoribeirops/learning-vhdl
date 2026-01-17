library ieee;
use ieee.std_logic_1164.all;

entity tb_mux2x1 is
end tb_mux2x1;

architecture test of tb_mux2x1 is
    signal A, B, S, Y : std_logic;
    component mux2x1
        port (A, B : in std_logic; S : in std_logic; Y : out std_logic);
    end component;

begin
    uut: mux2x1 port map (A => A, B => B, S => S, Y => Y);

    process
    begin
        A <= '0'; B <= '0'; S <= '0'; wait for 10 ns;
        A <= '0'; B <= '1'; S <= '0'; wait for 10 ns;
        A <= '1'; B <= '0'; S <= '0'; wait for 10 ns;
        A <= '1'; B <= '1'; S <= '0'; wait for 10 ns;
        A <= '0'; B <= '0'; S <= '1'; wait for 10 ns;
        A <= '0'; B <= '1'; S <= '1'; wait for 10 ns;
        A <= '1'; B <= '0'; S <= '1'; wait for 10 ns;
        A <= '1'; B <= '1'; S <= '1'; wait for 10 ns;
        wait;
    end process;
end test;
