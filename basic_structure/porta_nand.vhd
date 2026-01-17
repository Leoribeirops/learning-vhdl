library ieee;
use ieee.std_logic_1164.all;

entity nand_gate is
    port (
        A, B : in std_logic;
        Y    : out std_logic
    );
end nand_gate;

architecture behavior of nand_gate is
begin
    Y <= not (A and B);
end behavior;
