library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity tb_fsm_mealy_101 is
end tb_fsm_mealy_101;

architecture behavior of fsm_mealy_101_tb is

    component fsm_mealy_101
        Port (
            clk : in std_logic;
            rst : in std_logic;
            x   : in std_logic;
            z   : out std_logic
        );
    end component;

    signal clk_tb : std_logic := '0';
    signal rst_tb : std_logic := '0';
    signal x_tb   : std_logic := '0';
    signal z_tb   : std_logic;

    constant clk_period : time := 20 ns;

begin

    -- Instancia a FSM
    uut: fsm_mealy_101
        port map (
            clk => clk_tb,
            rst => rst_tb,
            x   => x_tb,
            z   => z_tb
        );

    -- Geração do clock
    clk_process :process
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
        -- Reset inicial
        rst_tb <= '1';
        wait for clk_period;
        rst_tb <= '0';

        -- Aguarda 1 ciclo
        wait for clk_period;

        -- Aplica a sequência: 1 0 1 => Espera-se z='1' após a última entrada
        x_tb <= '1';
        wait for clk_period;

        x_tb <= '0';
        wait for clk_period;

        x_tb <= '1';  -- Aqui a sequência 101 deve ser reconhecida
        wait for clk_period;

        -- Aplica ruído
        x_tb <= '1';
        wait for clk_period;
        x_tb <= '1';
        wait for clk_period;
        x_tb <= '0';
        wait for clk_period;

        -- Repete a sequência 101
        x_tb <= '1';
        wait for clk_period;
        x_tb <= '0';
        wait for clk_period;
        x_tb <= '1';  -- Deve detectar 101 de novo
        wait for clk_period;

        wait for 3 * clk_period;

        -- Finaliza simulação
        wait;
    end process;

end behavior;
