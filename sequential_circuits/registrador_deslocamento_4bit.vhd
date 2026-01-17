library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity flip_flop_d_reset is
    Port (
        D     : in  STD_LOGIC;
        CLK   : in  STD_LOGIC;
        RESET : in  STD_LOGIC;
        Q     : out STD_LOGIC
    );
end flip_flop_d_reset;

architecture Behavioral of flip_flop_d_reset is
begin
    process(CLK, RESET)
    begin
        if RESET = '1' then
            Q <= '0';
        elsif rising_edge(CLK) then
            Q <= D;
        end if;
    end process;
end Behavioral;


-- arquivo: ff_d_pkg.vhd
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

package ff_d_pkg is
component flip_flop_d_reset is
    Port (
        D     : in  STD_LOGIC;
        CLK   : in  STD_LOGIC;
        RESET : in  STD_LOGIC;
        Q     : out STD_LOGIC
    );
end component;

end package ff_d_pkg;

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.ff_d_pkg.all;  -- importa o componente flip_flop_d_nand

entity registrador_deslocamento_4bit is
    Port (
        CLK      : in  STD_LOGIC;
        RESET    : in  STD_LOGIC;
        C1, C0   : in  STD_LOGIC; -- Controle de operação
        I        : in  STD_LOGIC_VECTOR(3 downto 0); -- Entrada paralela
        S_LEFT   : in  STD_LOGIC; -- Entrada serial esquerda
        S_RIGHT  : in  STD_LOGIC; -- Entrada serial direita
        Q        : out STD_LOGIC_VECTOR(3 downto 0)
    );
end registrador_deslocamento_4bit;

architecture Structural of registrador_deslocamento_4bit is

    -- Sinais internos para armazenar saídas dos FFs
    signal q_int : STD_LOGIC_VECTOR(3 downto 0);
    signal d_mux : STD_LOGIC_VECTOR(3 downto 0);

begin

    -- Lógica dos MUXes (1 por bit)
process(C1, C0, q_int, I, S_LEFT, S_RIGHT)
    variable sel : STD_LOGIC_VECTOR(1 downto 0);
begin
    sel := C1 & C0;

    case sel is
        when "00" =>  -- manter
            d_mux <= q_int;
        when "01" =>  -- deslocamento à direita
            d_mux(3) <= S_RIGHT;
            d_mux(2) <= q_int(3);
            d_mux(1) <= q_int(2);
            d_mux(0) <= q_int(1);
        when "10" =>  -- deslocamento à esquerda
            d_mux(3) <= q_int(2);
            d_mux(2) <= q_int(1);
            d_mux(1) <= q_int(0);
            d_mux(0) <= S_LEFT;
        when others => -- "11": carga paralela
            d_mux <= I;
    end case;
end process;


    -- Instanciando Flip-Flops com Reset
    FF0: entity work.flip_flop_d_reset port map(D => d_mux(0), CLK => CLK, RESET => RESET, Q => q_int(0));
    FF1: entity work.flip_flop_d_reset port map(D => d_mux(1), CLK => CLK, RESET => RESET, Q => q_int(1));
    FF2: entity work.flip_flop_d_reset port map(D => d_mux(2), CLK => CLK, RESET => RESET, Q => q_int(2));
    FF3: entity work.flip_flop_d_reset port map(D => d_mux(3), CLK => CLK, RESET => RESET, Q => q_int(3));

    Q <= q_int;

end Structural;
