library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_divisor_freq is
end tb_divisor_freq;

architecture Test of tb_divisor_freq is
    signal clk     : std_logic := '0';
    signal rst     : std_logic := '1';
    signal div2N   : std_logic;

    component divisor_freq
        Port (
            clk     : in  std_logic;
            rst     : in  std_logic;
            div2N   : out std_logic
        );
    end component;

begin

    uut: divisor_freq
        port map (
            clk => clk,
            rst => rst,
            div2N => div2N
        );

    -- Clock: período de 10 ns
    clk_process : process
    begin
        while now < 200 ns loop
            clk <= '0';
            wait for 5 ns;
            clk <= '1';
            wait for 5 ns;
        end loop;
        wait;
    end process;

    -- Reset: ativo por 15 ns
    stim_proc : process
    begin
        wait for 15 ns;
        rst <= '0';
        wait;
    end process;

end Test;
