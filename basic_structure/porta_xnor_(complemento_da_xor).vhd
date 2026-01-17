library ieee;
use ieee.std_logic_1164.all;

entity xnor_gate is
    port (
        A, B : in std_logic;
        Y    : out std_logic
    );
end xnor_gate;

architecture behavior of xnor_gate is
begin
    Y <= not (A xor B);
end behavior;
