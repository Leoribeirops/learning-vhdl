library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity fsm_moore_101_structural is
    Port (
        clk : in std_logic;
        rst : in std_logic;
        x   : in std_logic;
        z   : out std_logic
    );
end fsm_moore_101_structural;

architecture Structural of fsm_moore_101_structural is

    -- Componente Flip-Flop D
    component dff
        Port (
            clk : in std_logic;
            rst : in std_logic;
            d   : in std_logic;
            q   : out std_logic
        );
    end component;

    -- Sinais internos
    signal q0, q1 : std_logic; -- Estado atual
    signal d0, d1 : std_logic; -- Próximo estado
    signal not_q0, not_q1, not_x : std_logic;

begin

    -- Portas NOT
    not_q0 <= not q0;
    not_q1 <= not q1;
    not_x  <= not x;

    -- Equações para os próximos estados (extraídas dos mapas de Karnaugh)
    d1 <= (not_q1 and q0 and x) or (q1 and not_q0 and x);
    d0 <= (not_q1 and not_q0 and x) or (q1 and q0 and not_x);

    -- Saída Moore
    z <= q1 and q0;

    -- Flip-flops D
    ff0: dff port map(clk => clk, rst => rst, d => d0, q => q0);
    ff1: dff port map(clk => clk, rst => rst, d => d1, q => q1);

end Structural;
