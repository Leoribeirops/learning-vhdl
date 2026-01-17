library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

package alu_pkg is
    subtype word is STD_LOGIC_VECTOR(3 downto 0);
    type alu_op_t is (
        OP_ADD,
        OP_SUB,
        OP_AND,
        OP_OR,
        OP_XOR,
        OP_NOT,
        OP_SHL,
        OP_SHR
    );
end package;

package body alu_pkg is
end package body;

-- ==========================
-- Soma/Subtração
-- ==========================
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL; 

entity adder_subtractor is
    Port (
        A, B     : in  STD_LOGIC_VECTOR(3 downto 0);
        Sel      : in  STD_LOGIC; -- 0 = add, 1 = sub
        Result   : out STD_LOGIC_VECTOR(3 downto 0);
        Carry    : out STD_LOGIC;
        Overflow : out STD_LOGIC
    );
end adder_subtractor;

architecture Behavioral of adder_subtractor is
    signal B_int : STD_LOGIC_VECTOR(3 downto 0);
    signal SUM   : STD_LOGIC_VECTOR(4 downto 0);
begin
    B_int <= B when Sel = '0' else std_logic_vector(unsigned(not B) + 1);
    SUM <= std_logic_vector(unsigned('0' & A) + unsigned('0' & B_int));
    Result   <= SUM(3 downto 0);
    Carry    <= SUM(4);
    Overflow <= (A(3) xor B_int(3)) xor SUM(3) xor SUM(4); -- simples detecção de overflow
end Behavioral;

-- ==========================
-- Unidade Lógica
-- ==========================

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity logic_unit is
    Port (
        A, B   : in  STD_LOGIC_VECTOR(3 downto 0);
        NOT_A : out STD_LOGIC_VECTOR(3 downto 0);
        AND_R : out STD_LOGIC_VECTOR(3 downto 0);
        OR_R  : out STD_LOGIC_VECTOR(3 downto 0);
        XOR_R : out STD_LOGIC_VECTOR(3 downto 0)
    );
end logic_unit;

architecture Behavioral of logic_unit is
begin
    NOT_A <= not A;
    AND_R <= A and B;
    OR_R  <= A or B;
    XOR_R <= A xor B;
end Behavioral;

-- ==========================
-- Shifter
-- ==========================

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity shifter is
    Port (
        A        : in  STD_LOGIC_VECTOR(3 downto 0);
        SHL_R    : out STD_LOGIC_VECTOR(3 downto 0);
        SHR_R    : out STD_LOGIC_VECTOR(3 downto 0)
    );
end shifter;

architecture Behavioral of shifter is
begin
    SHL_R <= A(2 downto 0) & '0';
    SHR_R <= '0' & A(3 downto 1);
end Behavioral;

-- ==========================
-- ALU Top-Level
-- ==========================

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity alu is
    Port (
        A, B     : in  STD_LOGIC_VECTOR(3 downto 0);
        OP       : in  STD_LOGIC_VECTOR(2 downto 0); -- Código da operação
        R        : out STD_LOGIC_VECTOR(3 downto 0);
        Carry    : out STD_LOGIC;
        Overflow : out STD_LOGIC;
        Zero     : out STD_LOGIC
    );
end alu;

architecture Structural of alu is
    use work.alu_pkg.all;

    -- Resultados intermediários
    signal sum_result, sub_result : STD_LOGIC_VECTOR(3 downto 0);
    signal logic_not, logic_and, logic_or, logic_xor : STD_LOGIC_VECTOR(3 downto 0);
    signal shl_result, shr_result : STD_LOGIC_VECTOR(3 downto 0);
    signal carry_add, ovf_add, carry_sub, ovf_sub : STD_LOGIC;

    signal op_sel : alu_op_t;

    -- Novo sinal interno para o resultado
    signal result_internal : STD_LOGIC_VECTOR(3 downto 0);
begin

    -- Conversão do vetor de bits para tipo enumerado
    process(OP)
    begin
        case OP is
            when "000" => op_sel <= OP_ADD;
            when "001" => op_sel <= OP_SUB;
            when "010" => op_sel <= OP_AND;
            when "011" => op_sel <= OP_OR;
            when "100" => op_sel <= OP_XOR;
            when "101" => op_sel <= OP_NOT;
            when "110" => op_sel <= OP_SHL;
            when "111" => op_sel <= OP_SHR;
            when others => op_sel <= OP_ADD;
        end case;
    end process;

    -- Instância do somador e subtrator
    ADD_SUB: entity work.adder_subtractor
        port map (
            A => A,
            B => B,
            Sel => '0',
            Result => sum_result,
            Carry => carry_add,
            Overflow => ovf_add
        );

    SUB_UNIT: entity work.adder_subtractor
        port map (
            A => A,
            B => B,
            Sel => '1',
            Result => sub_result,
            Carry => carry_sub,
            Overflow => ovf_sub
        );

    -- Unidade lógica
    LOGIC: entity work.logic_unit
        port map (
            A => A,
            B => B,
            NOT_A => logic_not,
            AND_R => logic_and,
            OR_R  => logic_or,
            XOR_R => logic_xor
        );

    -- Shifter
    SHIFT: entity work.shifter
        port map (
            A => A,
            SHL_R => shl_result,
            SHR_R => shr_result
        );

    -- MUX principal da ALU
    process(op_sel, sum_result, sub_result, logic_and, logic_or, logic_xor, logic_not, shl_result, shr_result)
    begin
        case op_sel is
            when OP_ADD     => result_internal <= sum_result; Carry <= carry_add; Overflow <= ovf_add;
            when OP_SUB     => result_internal <= sub_result; Carry <= carry_sub; Overflow <= ovf_sub;
            when OP_AND     => result_internal <= logic_and;  Carry <= '0'; Overflow <= '0';
            when OP_OR      => result_internal <= logic_or;   Carry <= '0'; Overflow <= '0';
            when OP_XOR     => result_internal <= logic_xor;  Carry <= '0'; Overflow <= '0';
            when OP_NOT     => result_internal <= logic_not;  Carry <= '0'; Overflow <= '0';
            when OP_SHL     => result_internal <= shl_result; Carry <= '0'; Overflow <= '0';
            when OP_SHR     => result_internal <= shr_result; Carry <= '0'; Overflow <= '0';
        end case;
    end process;

    -- Saídas finais
    R    <= result_internal;
    Zero <= '1' when result_internal = "0000" else '0';

end Structural;
