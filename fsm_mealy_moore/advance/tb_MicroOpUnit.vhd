library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_MicroOpUnit is
end tb_MicroOpUnit;

architecture sim of tb_MicroOpUnit is
    signal clk     : STD_LOGIC := '0';
    signal op_sel  : STD_LOGIC_VECTOR(1 downto 0);
    signal R1      : STD_LOGIC_VECTOR(7 downto 0);
    signal result  : STD_LOGIC_VECTOR(7 downto 0);

    component MicroOpUnit
        Port (
            clk     : in  STD_LOGIC;
            op_sel  : in  STD_LOGIC_VECTOR(1 downto 0);
            R1      : in  STD_LOGIC_VECTOR(7 downto 0);
            result  : out STD_LOGIC_VECTOR(7 downto 0)
        );
    end component;

begin
    UUT: MicroOpUnit
        port map (
            clk     => clk,
            op_sel  => op_sel,
            R1      => R1,
            result  => result
        );

    -- Clock process
    clk_process: process
    begin
        while true loop
            clk <= '0';
            wait for 10 ns;
            clk <= '1';
            wait for 10 ns;
        end loop;
    end process;

    -- Stimulus process
    stim_proc: process
    begin
        R1 <= "11010010"; -- valor base (D2h)

        wait for 20 ns; -- aplicar sr
        op_sel <= "00";
        wait for 20 ns;

        op_sel <= "01"; -- aplicar sl
        wait for 20 ns;

        op_sel <= "10"; -- aplicar and
        wait for 20 ns;

        op_sel <= "11"; -- aplicar not
        wait for 20 ns;

        wait;
    end process;

end sim;
