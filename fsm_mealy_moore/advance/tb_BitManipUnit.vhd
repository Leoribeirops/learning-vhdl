library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_BitManipUnit is
end tb_BitManipUnit;

architecture sim of tb_BitManipUnit is
    signal clk    : STD_LOGIC := '0';
    signal start  : STD_LOGIC := '0';
    signal R0_in  : STD_LOGIC_VECTOR(7 downto 0);
    signal Rx_in  : STD_LOGIC_VECTOR(15 downto 0);
    signal R0_out : STD_LOGIC_VECTOR(7 downto 0);
    signal Rx_out : STD_LOGIC_VECTOR(15 downto 0);

    component BitManipUnit
        Port (
            clk    : in  STD_LOGIC;
            start  : in  STD_LOGIC;
            R0_in  : in  STD_LOGIC_VECTOR(7 downto 0);
            Rx_in  : in  STD_LOGIC_VECTOR(15 downto 0);
            R0_out : out STD_LOGIC_VECTOR(7 downto 0);
            Rx_out : out STD_LOGIC_VECTOR(15 downto 0)
        );
    end component;

begin

    UUT: BitManipUnit
        port map (
            clk     => clk,
            start   => start,
            R0_in   => R0_in,
            Rx_in   => Rx_in,
            R0_out  => R0_out,
            Rx_out  => Rx_out
        );

    -- Clock process
    clk_process : process
    begin
        while true loop
            clk <= '0'; wait for 10 ns;
            clk <= '1'; wait for 10 ns;
        end loop;
    end process;

    -- Stimulus
    stim_proc: process
    begin
        -- Inicializa registradores
        R0_in <= "01010101";  -- 0x55
        Rx_in <= x"F0F0";     -- 0xF0F0
        wait for 20 ns;

        -- Aciona operação
        start <= '1';
        wait for 20 ns;
        start <= '0';

        -- Aguarda propagação
        wait for 40 ns;

        -- Fim da simulação
        wait;
    end process;

end sim;
