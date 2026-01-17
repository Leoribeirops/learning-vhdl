library ieee;
use ieee.std_logic_1164.all;

entity tb_full_adder_structural is
end tb_full_adder_structural;

architecture test of tb_full_adder_structural is
    signal A, B, Cin, S, Cout : std_logic;

    component full_adder_structural
        port (
            A, B, Cin : in std_logic;
            S, Cout   : out std_logic
        );
    end component;

begin
    uut: full_adder_structural port map (
        A => A, B => B, Cin => Cin,
        S => S, Cout => Cout
    );

    process
    begin
        A <= '0'; B <= '0'; Cin <= '0'; wait for 10 ns;
        A <= '0'; B <= '0'; Cin <= '1'; wait for 10 ns;
        A <= '0'; B <= '1'; Cin <= '0'; wait for 10 ns;
        A <= '0'; B <= '1'; Cin <= '1'; wait for 10 ns;
        A <= '1'; B <= '0'; Cin <= '0'; wait for 10 ns;
        A <= '1'; B <= '0'; Cin <= '1'; wait for 10 ns;
        A <= '1'; B <= '1'; Cin <= '0'; wait for 10 ns;
        A <= '1'; B <= '1'; Cin <= '1'; wait for 10 ns;
        wait;
    end process;
end test;
