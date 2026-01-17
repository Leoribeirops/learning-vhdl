library ieee;
use ieee.std_logic_1164.all;

entity xnor_gate is
    port (
        A, B : in std_logic;
        Y    : out std_logic
    );
end xnor_gate;

architecture structural of xnor_gate is

    -- Sinal interno para receber a saída da XOR
    signal xor_out : std_logic;

    -- Componente da XOR previamente implementada
    component xor_structural
        port (
            A, B : in std_logic;
            Y    : out std_logic
        );
    end component;

begin
    -- Instanciação da XOR
    U1: xor_structural port map (
        A => A,
        B => B,
        Y => xor_out   );
    -- Inversão da saída da XOR para formar a XNOR
    Y <= not xor_out;

end structural;