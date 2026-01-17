library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_multi_divisor_freq is
end tb_multi_divisor_freq;

architecture sim of tb_multi_divisor_freq is
    signal clk  : std_logic := '0';
    signal rst  : std_logic := '1';
    signal f2, f4, f8, f16 : std_logic;

    component multi_divisor_freq
        Port (
            clk  : in  std_logic;
            rst  : in  std_logic;
            f2   : out std_logic;
            f4   : out std_logic;
            f8   : out std_logic;
            f16  : out std_logic
        );
    end component;

begin

    uut: multi_divisor_freq port map (
        clk => clk,
        rst => rst,
        f2  => f2,
        f4  => f4,
        f8  => f8,
        f16 => f16
    );

    -- Geração do clock
    clk_process : process
    begin
        while now < 500 ns loop
            clk <= '0'; wait for 5 ns;
            clk <= '1'; wait for 5 ns;
        end loop;
        wait;
    end process;

    -- Reset inicial
    stim_proc: process
    begin
        wait for 20 ns;
        rst <= '0';
        wait;
    end process;

end sim;
