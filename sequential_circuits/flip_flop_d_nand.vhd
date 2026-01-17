library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity flip_flop_d_nand is
    Port (
        D   : in  STD_LOGIC;
        CLK : in  STD_LOGIC;
        Q   : out STD_LOGIC;
        Qn  : out STD_LOGIC
    );
end flip_flop_d_nand;

architecture Structural of flip_flop_d_nand is

    signal n1, n2, n3, n4, n5, n6, n7, n8 : STD_LOGIC;

begin
    -- Mestre
    n1 <= not (D and CLK);      -- NAND1
    n2 <= not ((not D) and CLK);-- NAND2
    n3 <= not (n1 and n4);      -- NAND3
    n4 <= not (n2 and n3);      -- NAND4

    -- Escravo
    n5 <= not (n3 and (not CLK)); -- NAND5
    n6 <= not (n4 and (not CLK)); -- NAND6
    n7 <= not (n5 and n8);        -- NAND7
    n8 <= not (n6 and n7);        -- NAND8

    Q  <= n7;
    Qn <= n8;

end Structural;
