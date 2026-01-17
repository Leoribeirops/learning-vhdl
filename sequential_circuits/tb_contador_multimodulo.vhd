library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_contador_multimodulo is
end tb_contador_multimodulo;

architecture Behavioral of tb_contador_multimodulo is

    -- Component declaration
    component contador_multimodulo
        Port (
            clk  : in  std_logic;
            rst  : in  std_logic;
            A, B : in  std_logic;
            Q    : out std_logic_vector(2 downto 0)
        );
    end component;

    -- Signals to connect to UUT
    signal clk  : std_logic := '0';
    signal rst  : std_logic := '0';
    signal A, B : std_logic := '0';
    signal Q    : std_logic_vector(2 downto 0);

    -- Clock period
    constant clk_period : time := 10 ns;

begin

    -- Instantiate UUT
    uut: contador_multimodulo
        port map (
            clk => clk,
            rst => rst,
            A   => A,
            B   => B,
            Q   => Q
        );

    -- Clock generator
    clk_process: process
    begin
        while true loop
            clk <= '0';
            wait for clk_period / 2;
            clk <= '1';
            wait for clk_period / 2;
        end loop;
    end process;

    -- Stimulus process
    stim_proc: process
    begin
        -- Inicialização com reset
        rst <= '1';
        wait for clk_period;
        rst <= '0';

        -- Teste AB = "00" → módulo 5 (reset em 4)
        A <= '0'; B <= '0';
        wait for 60 ns;

        -- Teste AB = "01" → módulo 6 (reset em 5)
        A <= '0'; B <= '1';
        wait for 70 ns;

        -- Teste AB = "10" → módulo 7 (reset em 6)
        A <= '1'; B <= '0';
        wait for 80 ns;

        -- Teste AB = "11" → módulo 8 (reset em 7)
        A <= '1'; B <= '1';
        wait for 90 ns;

        -- Teste com reset externo acionado
        rst <= '1';
        wait for clk_period;
        rst <= '0';

        -- Continua livremente por mais ciclos
        wait for 50 ns;

        wait; -- fim da simulação
    end process;

end Behavioral;
