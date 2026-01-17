library ieee;
use ieee.std_logic_1164.all;

entity and3_gate is
    port (
        A, B, C : in std_logic;
        Y       : out std_logic
    );
end and3_gate;

architecture behavior of and3_gate is
begin
    Y <= A and B and C;
end behavior;
