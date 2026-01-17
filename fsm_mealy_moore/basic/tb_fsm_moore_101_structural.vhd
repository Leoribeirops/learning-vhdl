library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_fsm_moore_101_structural is
end tb_fsm_moore_101_structural;

architecture behavior of tb_fsm_moore_101_structural is

    -- Componentes
    component fsm_moore_101_structural
        Port (
            clk : in std_logic;
            rst : in std_logic;
            x   : in std_logic;
            z   : out std_logic
        );
    end component;

    -- Sinais de estímulo
    signal clk_tb : std_logic := '0';
    signal rst_tb : std_logic := '1';
    signal x_tb   : std_logic := '0';
    signal z_tb   : std_logic;

    -- Clock
    constant clk_period : time := 10 ns;

begin

    -- Instancia a FSM
    uut: fsm_moore_101_structural port map(
        clk => clk_tb,
        rst => rst_tb,
        x   => x_tb,
        z   => z_tb
    );

    -- Geração de clock
    clk_process : process
    begin
        while true loop
            clk_tb <= '0';
            wait for clk_period / 2;
            clk_tb <= '1';
            wait for clk_period / 2;
        end loop;
    end process;

    -- Estímulos
    stim_proc: process
    begin
        wait for 20 ns;
        rst_tb <= '0';

        -- Sequência: 1 0 1 (espera z=1 após isso)
        x_tb <= '1'; wait for clk_period;
        x_tb <= '0'; wait for clk_period;
        x_tb <= '1'; wait for clk_period;

        -- Testa sobreposição (entrada contínua de dados)
        x_tb <= '0'; wait for clk_period;
        x_tb <= '1'; wait for clk_period;

        -- Fim do teste
        wait;
    end process;

end behavior;
