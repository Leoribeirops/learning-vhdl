-- arquivo: flip_flop_d_nand.vhd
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
    n1 <= not (D and CLK);
    n2 <= not ((not D) and CLK);
    n3 <= not (n1 and n4);
    n4 <= not (n2 and n3);

    -- Escravo
    n5 <= not (n3 and (not CLK));
    n6 <= not (n4 and (not CLK));
    n7 <= not (n5 and n8);
    n8 <= not (n6 and n7);

    Q  <= n7;
    Qn <= n8;
end Structural;


-- arquivo: ff_d_pkg.vhd
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

package ff_d_pkg is
    component flip_flop_d_nand
        Port (
            D   : in  STD_LOGIC;
            CLK : in  STD_LOGIC;
            Q   : out STD_LOGIC;
            Qn  : out STD_LOGIC
        );
    end component;
end package ff_d_pkg;


-- arquivo: registrador_4bit.vhd

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.ff_d_pkg.all;  -- Importa o componente flip_flop_d_nand

entity registrador_4bit is
    Port (
        D    : in  STD_LOGIC_VECTOR(3 downto 0); -- Dados de entrada
        CLK  : in  STD_LOGIC;                    -- Clock
        LOAD : in  STD_LOGIC;                    -- Sinal de carga
        Q    : buffer STD_LOGIC_VECTOR(3 downto 0) -- Saída dos bits armazenados
    );
end registrador_4bit;

architecture Structural of registrador_4bit is
    signal mux_out : STD_LOGIC_VECTOR(3 downto 0); -- Saídas dos multiplexadores
    signal qn_aux  : STD_LOGIC_VECTOR(3 downto 0); -- Saídas complementares dos FFs (opcional)
begin

    -- MUXes para decidir entre manter ou carregar
    mux_out(0) <= D(0) when LOAD = '1' else Q(0);
    mux_out(1) <= D(1) when LOAD = '1' else Q(1);
    mux_out(2) <= D(2) when LOAD = '1' else Q(2);
    mux_out(3) <= D(3) when LOAD = '1' else Q(3);

    -- Instanciando os 4 Flip-Flops tipo D baseados em NAND
    FF0: flip_flop_d_nand port map(D => mux_out(0), CLK => CLK, Q => Q(0), Qn => qn_aux(0));
    FF1: flip_flop_d_nand port map(D => mux_out(1), CLK => CLK, Q => Q(1), Qn => qn_aux(1));
    FF2: flip_flop_d_nand port map(D => mux_out(2), CLK => CLK, Q => Q(2), Qn => qn_aux(2));
    FF3: flip_flop_d_nand port map(D => mux_out(3), CLK => CLK, Q => Q(3), Qn => qn_aux(3));

end Structural;
