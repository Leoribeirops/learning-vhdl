library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_BitLogicUnit is
end tb_BitLogicUnit;

architecture sim of tb_BitLogicUnit is
    signal clk     : STD_LOGIC := '0';
    signal enable  : STD_LOGIC := '0';
    signal op_sel  : STD_LOGIC_VECTOR(2 downto 0);
    signal R0      : STD_LOGIC_VECTOR(7 downto 0) := "11110000";
    signal R1      : STD_LOGIC_VECTOR(15 downto 0) := x"AAAA";
    signal Rx      : STD_LOGIC_VECTOR(15 downto 0) := x"1234";
    signal R0_out  : STD_LOGIC_VECTOR(7 downto 0);
    signal R1_out  : STD_LOGIC_VECTOR(15 downto 0);
    signal Rx_out  : STD_LOGIC_VECTOR(15 downto 0);

    component BitLogicUnit
        Port (
            clk     : in  STD_LOGIC;
            enable  : in  STD_LOGIC;
            op_sel  : in  STD_LOGIC_VECTOR(2 downto 0);
            R0      : in  STD_LOGIC_VECTOR(7 downto 0);
            R1      : in  STD_LOGIC_VECTOR(15 downto 0);
            Rx      : in  STD_LOGIC_VECTOR(15 downto 0);
            R0_out  : out STD_LOGIC_VECTOR(7 downto 0);
            R1_out  : out STD_LOGIC_VECTOR(15 downto 0);
            Rx_out  : out STD_LOGIC_VECTOR(15 downto 0)
        );
    end component;

begin
    uut: BitLogicUnit
        port map (
            clk => clk,
            enable => enable,
            op_sel => op_sel,
            R0 => R0,
            R1 => R1,
            Rx => Rx,
            R0_out => R0_out,
            R1_out => R1_out,
            Rx_out => Rx_out
        );

    -- Geração do clock: 20ns período
    clk_process: process
    begin
        while true loop
            clk <= '0'; wait for 10 ns;
            clk <= '1'; wait for 10 ns;
        end loop;
    end process;

    stim_proc: process
    begin
        -- operação 000
        enable <= '1'; op_sel <= "000"; wait for 20 ns;
        -- operação 001
        op_sel <= "001"; wait for 20 ns;
        -- operação 010
        op_sel <= "010"; wait for 20 ns;
        -- operação 011
        op_sel <= "011"; wait for 20 ns;
        -- operação 100
        op_sel <= "100"; wait for 20 ns;

        enable <= '0'; wait;
    end process;

end sim;
