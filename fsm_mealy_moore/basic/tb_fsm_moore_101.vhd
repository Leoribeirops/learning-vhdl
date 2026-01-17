library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_fsm_moore_101 is
end tb_fsm_moore_101;

architecture sim of tb_fsm_moore_101 is
    signal clk_tb : std_logic := '0';
    signal rst_tb : std_logic := '1';
    signal x_tb   : std_logic := '0';
    signal z_tb   : std_logic;

    component fsm_moore_101
        Port (
            clk : in std_logic;
            rst : in std_logic;
            x   : in std_logic;
            z   : out std_logic
        );
    end component;

begin
    UUT: fsm_moore_101 port map (
        clk => clk_tb,
        rst => rst_tb,
        x   => x_tb,
        z   => z_tb
    );

    -- Clock de 20ns (50 MHz)
    clk_process : process
    begin
        while now < 300 ns loop
            clk_tb <= '0';
            wait for 10 ns;
            clk_tb <= '1';
            wait for 10 ns;
        end loop;
        wait;
    end process;

    -- Estímulos
    stim_proc : process
    begin
        -- Reset inicial
        wait for 20 ns;
        rst_tb <= '0';

        -- Sequência de bits para teste da FSM (inclui 101)
        wait for 20 ns; x_tb <= '1';  -- S0 → S1
        wait for 20 ns; x_tb <= '0';  -- S1 → S2
        wait for 20 ns; x_tb <= '1';  -- S2 → S3 (z = 1)
        wait for 20 ns; x_tb <= '1';  -- S3 → S1
        wait for 20 ns; x_tb <= '0';  -- S1 → S2
        wait for 20 ns; x_tb <= '1';  -- S2 → S3 (z = 1)
        wait;

    end process;

end sim;
