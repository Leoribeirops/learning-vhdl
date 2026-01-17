library ieee;
use ieee.std_logic_1164.all;

entity xor_structural is
    port (
        A, B : in std_logic;
        Y    : out std_logic
    );
end xor_structural;

architecture structural of xor_structural is
    signal nota, notb, t1, t2 : std_logic;
begin
    nota <= not A;
    notb <= not B;
    t1 <= A and notb;
    t2 <= nota and B;
    Y <= t1 or t2;
end structural;
