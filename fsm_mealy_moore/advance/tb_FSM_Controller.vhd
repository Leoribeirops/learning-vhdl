library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_FSM_Controller is
end tb_FSM_Controller;

architecture sim of tb_FSM_Controller is
    -- Sinais para conectar à UUT
    signal clk      : STD_LOGIC := '0';
    signal reset    : STD_LOGIC := '0';
    signal start    : STD_LOGIC := '0';
    signal data_in  : STD_LOGIC_VECTOR(7 downto 0) := (others => '0');
    signal data_out : STD_LOGIC_VECTOR(7 downto 0);
    signal done     : STD_LOGIC;

    component FSM_Controller
        Port (
            clk      : in  STD_LOGIC;
            reset    : in  STD_LOGIC;
            start    : in  STD_LOGIC;
            data_in  : in  STD_LOGIC_VECTOR(7 downto 0);
            data_out : out STD_LOGIC_VECTOR(7 downto 0);
            done     : out STD_LOGIC
        );
    end component;

begin
    -- Instancia a unidade sob teste (UUT)
    uut: FSM_Controller
        port map (
            clk      => clk,
            reset    => reset,
            start    => start,
            data_in  => data_in,
            data_out => data_out,
            done     => done
        );

    -- Clock de 20ns (50MHz)
    clk_process: process
    begin
        while true loop
            clk <= '0'; wait for 10 ns;
            clk <= '1'; wait for 10 ns;
        end loop;
    end process;

    -- Estímulos
    stim_proc: process
    begin
        -- Reset inicial
        reset <= '1'; wait for 20 ns;
        reset <= '0'; wait for 20 ns;

        -- Inicia a operação
        start <= '1'; wait for 20 ns;
        start <= '0';

        -- Estado S1: dado1 = 8
        data_in <= x"08"; wait for 20 ns;

        -- Estado S2: dado2 = 4
        data_in <= x"04"; wait for 20 ns;

        -- Estado S3: dado3 = 99 (não usado, apenas carregado)
        data_in <= x"63"; wait for 20 ns;

        -- Aguarda execução da soma e divisão
        wait for 80 ns;

        -- Verifica resultado: (8 + 4) / 2 = 6 = 00000110
        assert data_out = x"06"
        report "ERRO: resultado incorreto! Esperado: 0x06" severity error;

        assert done = '1'
        report "ERRO: sinal DONE não foi ativado" severity error;

        wait;
    end process;

end sim;
