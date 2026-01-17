library ieee;
use ieee.std_logic_1164.all;

use ieee.numeric_std.all;

entity tb_SomaNTop is
end entity;

architecture tb of tb_SomaNTop is

  constant N : integer := 8;

  constant Tclk : time := 10 ns;

  signal clk : std_logic := '0';

  signal rst_n  : std_logic := '0';

  signal start  : std_logic := '0';

  signal DataIn : std_logic_vector(N - 1 downto 0) := (others => '0');

  signal DataOut : std_logic_vector(N - 1 downto 0);

  signal done_o : std_logic;

  -- Casos de teste: (Base, Multiplicador, Saída Esperada)

  type t_case is record

    base : natural;

    mult : natural;

    expect : natural;

  end record;

  type t_case_array is array (natural range <>) of t_case;

  constant test_vectors : t_case_array(0 to 5) := (

    (base => 3, mult => 4, expect => 12),

    (base => 2, mult => 5, expect => 10),

    (base => 7, mult => 3, expect => 21),

    (base => 0, mult => 6, expect => 0),

    (base => 4, mult => 0, expect => 0),

    (base => 1, mult => 8, expect => 8)

  );

begin

  -- DUT

  dut : entity work.SomaNTop

    generic map(N => N)

    port map(

      clk => clk,

      rst_n  => rst_n,

      start  => start,

      DataIn  => DataIn,

      DataOut => DataOut,

      done_o  => done_o

    );

  -- Clock

  clk <= not clk after Tclk/2;

  -- Sequência de estímulos

  stim : process

  begin

    -- Reset inicial

    rst_n <= '0';

    wait for 2 * Tclk;

    rst_n <= '1';

    wait for Tclk;

    -- Loop de casos

    for i in test_vectors'range loop

      report "=== Teste " & integer'image(i + 1) &

        ": Base=" & integer'image(test_vectors(i).base) &

        " Mult=" & integer'image(test_vectors(i).mult) &

        " Esperado=" & integer'image(test_vectors(i).expect) & " ===";

      -- S0: aplicar base (R0)

      DataIn <= std_logic_vector(to_unsigned(test_vectors(i).base, N));

      start  <= '1';

      wait until rising_edge(clk);

      start  <= '0';

      -- S1: aplicar multiplicador (R1)

      wait until rising_edge(clk);

      DataIn <= std_logic_vector(to_unsigned(test_vectors(i).mult, N));

      wait until rising_edge(clk);

      -- A partir daqui DUT é auto-contido; DataIn livre

      DataIn <= (others => '0');

      -- Espera DUT terminar

      wait until done_o = '1';

      wait for 1 ns; -- margem

      -- Checagem

      assert DataOut = std_logic_vector(to_unsigned(test_vectors(i).expect, N))

      report "ERRO no Teste " & integer'image(i + 1) &

        ": obtido=" & integer'image(to_integer(unsigned(DataOut))) &

        ", esperado=" & integer'image(test_vectors(i).expect)

        severity error;

      report "OK no Teste " & integer'image(i + 1) &

        ": Resultado correto = " & integer'image(to_integer(unsigned(DataOut)));

      -- Reset antes do próximo caso

      rst_n <= '0';

      wait for 2 * Tclk;

      rst_n <= '1';

      wait until rising_edge(clk);

    end loop;

    report "Todos os testes concluídos.";

    wait;
    -- mantém simulação aberta

  end process;

end architecture tb;