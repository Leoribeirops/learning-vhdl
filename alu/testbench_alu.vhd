library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.alu_pkg.all;  -- importa o tipo alu_op_t

entity testbench_alu is
end testbench_alu;

architecture sim of testbench_alu is
    signal A, B    : STD_LOGIC_VECTOR(3 downto 0);
    signal OP      : STD_LOGIC_VECTOR(2 downto 0);
    signal R       : STD_LOGIC_VECTOR(3 downto 0);
    signal Carry   : STD_LOGIC;
    signal Overflow: STD_LOGIC;
    signal Zero    : STD_LOGIC;
begin

    -- Instância da ALU
    DUT: entity work.alu
        port map (
            A => A,
            B => B,
            OP => OP,
            R => R,
            Carry => Carry,
            Overflow => Overflow,
            Zero => Zero
        );

    -- Processo de estímulo
    stimulus: process
    begin
        -- Teste 1: Soma (3 + 2)
        A <= "0011"; B <= "0010"; OP <= "000"; wait for 10 ns;

        -- Teste 2: Subtração (5 - 1)
        A <= "0101"; B <= "0001"; OP <= "001"; wait for 10 ns;

        -- Teste 3: AND (5 and 3)
        A <= "0101"; B <= "0011"; OP <= "010"; wait for 10 ns;

        -- Teste 4: OR (5 or 3)
        A <= "0101"; B <= "0011"; OP <= "011"; wait for 10 ns;

        -- Teste 5: XOR (5 xor 3)
        A <= "0101"; B <= "0011"; OP <= "100"; wait for 10 ns;

        -- Teste 6: NOT (not 5)
        A <= "0101"; B <= "0000"; OP <= "101"; wait for 10 ns;

        -- Teste 7: Shift left (3 << 1)
        A <= "0011"; B <= "0000"; OP <= "110"; wait for 10 ns;

        -- Teste 8: Shift right (8 >> 1)
        A <= "1000"; B <= "0000"; OP <= "111"; wait for 10 ns;

        -- Teste 9: Soma com carry/overflow (7 + 7 = 14)
        A <= "0111"; B <= "0111"; OP <= "000"; wait for 10 ns;

        -- Teste 10: Subtração negativa (1 - 5)
        A <= "0001"; B <= "0101"; OP <= "001"; wait for 10 ns;

        wait;
    end process;
end sim;
