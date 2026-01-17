library ieee;
use ieee.std_logic_1164.all;

entity full_adder is
    port (
        A, B, Cin : in std_logic;
        S, Cout   : out std_logic
    );
end full_adder;

architecture behavior of full_adder is
    signal AxorB : std_logic;
begin
    AxorB <= A xor B;
    S <= AxorB xor Cin;
    Cout <= (A and B) or (Cin and AxorB);
end behavior;
