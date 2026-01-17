library ieee;
use ieee.std_logic_1164.all;

entity full_adder_structural is
    port (
        A, B, Cin : in std_logic;
        S, Cout   : out std_logic
    );
end full_adder_structural;

architecture structural of full_adder_structural is

    -- Componentes
    component xor_gate
        port (
            A, B : in std_logic;
            Y    : out std_logic
        );
    end component;

    component and_gate
        port (
            A, B : in std_logic;
            Y    : out std_logic
        );
    end component;

    component or_gate
        port (
            A, B : in std_logic;
            Y    : out std_logic
        );
    end component;

    -- Sinais internos
    signal AxorB, S_temp, and1_out, and2_out : std_logic;

begin

    -- A xor B
    xor1: xor_gate port map (A => A, B => B, Y => AxorB);

    -- Soma final: (A xor B) xor Cin
    xor2: xor_gate port map (A => AxorB, B => Cin, Y => S);

    -- AND(A, B)
    and1: and_gate port map (A => A, B => B, Y => and1_out);

    -- AND(Cin, A xor B)
    and2: and_gate port map (A => Cin, B => AxorB, Y => and2_out);

    -- OR dos dois ANDs para gerar o Cout
    or1: or_gate port map (A => and1_out, B => and2_out, Y => Cout);

end structural;