library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity contador_multimodulo is
    Port (
        clk  : in  std_logic;
        rst  : in  std_logic;      -- reset síncrono externo
        A, B : in  std_logic;      -- seletor de módulo
        Q    : out std_logic_vector(2 downto 0)
    );
end contador_multimodulo;

architecture Behavioral of contador_multimodulo is

    -- Registradores individuais
    signal q0, q1, q2 : std_logic := '0';
    signal AB         : std_logic_vector(1 downto 0);
    signal reset_auto : std_logic;

    -- Sinais auxiliares para próxima contagem
    signal next_q0, next_q1, next_q2 : std_logic;

    -- Vetor de saída como unsigned
    signal count_vector : unsigned(2 downto 0);

begin

    -- Concatenação do estado atual em um vetor
    count_vector <= (q2 & q1 & q0);
    AB <= A & B;

    -- Lógica de reset automático comportamental
    process(AB, count_vector)
    begin
        case AB is
            when "00" =>  -- módulo 5
                if count_vector = "100" then
                    reset_auto <= '1';
                else
                    reset_auto <= '0';
                end if;
            when "01" =>  -- módulo 6
                if count_vector = "101" then
                    reset_auto <= '1';
                else
                    reset_auto <= '0';
                end if;
            when "10" =>  -- módulo 7
                if count_vector = "110" then
                    reset_auto <= '1';
                else
                    reset_auto <= '0';
                end if;
            when others =>  -- "11" → módulo 8
                if count_vector = "111" then
                    reset_auto <= '1';
                else
                    reset_auto <= '0';
                end if;
        end case;
    end process;

    -- MUX comportamental para incremento ou reset
    process(clk)
        variable temp : unsigned(2 downto 0);
    begin
        if rising_edge(clk) then
            if rst = '1' or reset_auto = '1' then
                -- reset total
                q0 <= '0';
                q1 <= '0';
                q2 <= '0';
            else
                -- incremento comportamental
                temp := count_vector + 1;
                q0 <= temp(0);
                q1 <= temp(1);
                q2 <= temp(2);
            end if;
        end if;
    end process;

    -- Saída concatenada
    Q <= q2 & q1 & q0;

end Behavioral;
