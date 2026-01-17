library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_ExpoTop is
end entity;

architecture tb of tb_ExpoTop is
  constant N : integer := 16; -- Usando 16 bits para comportar resultados maiores
  constant Tclk : time := 10 ns;

  signal clk     : std_logic := '0';
  signal rst_n   : std_logic := '0';
  signal start   : std_logic := '0';
  signal DataIn  : std_logic_vector(N-1 downto 0) := (others => '0');
  signal DataOut : std_logic_vector(N-1 downto 0);
  signal done_o  : std_logic;

  -- Casos de teste: (Base, Expoente, Saída Esperada)
  type t_case is record
    base   : natural;
    expo   : natural;
    expect : natural;
  end record;
  type t_case_array is array (natural range <>) of t_case;

  constant test_vectors : t_case_array := (
    (base => 3, expo => 4, expect => 81),    -- Caso principal
    (base => 4, expo => 3, expect => 64),
    (base => 10, expo => 2, expect => 100),
    (base => 2, expo => 5, expect => 32),
    (base => 7, expo => 0, expect => 1),     -- Caso expoente = 0
    (base => 8, expo => 1, expect => 8)      -- Caso expoente = 1
  );

begin
  -- DUT (Device Under Test)
  dut: entity work.ExpoTop
    generic map ( N => N )
    port map (
      clk     => clk,
      rst_n   => rst_n,
      start   => start,
      DataIn  => DataIn,
      DataOut => DataOut,
      done_o  => done_o
    );

  -- Clock
  clk <= not clk after Tclk/2;

  -- Sequência de estímulos
  stim: process
  begin
    -- Reset inicial
    rst_n <= '0';
    start <= '0';
    wait for 2*Tclk;
    rst_n <= '1';
    wait for Tclk;

    -- Loop de casos de teste
    for i in test_vectors'range loop
      report "=== Teste " & integer'image(i) &
             ": Base=" & integer'image(test_vectors(i).base) &
             " Expo=" & integer'image(test_vectors(i).expo) &
             " Esperado=" & integer'image(test_vectors(i).expect) & " ===";

      -- Pulso em 'start' para iniciar
      start <= '1';
      wait for Tclk;

      -- S_LOAD_BASE: Carrega a base
      DataIn <= std_logic_vector(to_unsigned(test_vectors(i).base, N));
      wait for Tclk;

      -- S_LOAD_EXPO: Carrega o expoente
      DataIn <= std_logic_vector(to_unsigned(test_vectors(i).expo, N));
      start  <= '0'; -- 'start' já pode ser desativado
      wait for Tclk;

      -- A partir daqui o DUT é autônomo.
      DataIn <= (others => '0');

      -- Espera o DUT terminar (com timeout para segurança)
      wait until done_o = '1' for 10 ms;

      -- Checagem do resultado
      assert done_o = '1'
        report "ERRO DE TIMEOUT no Teste " & integer'image(i)
        severity failure;
      
      wait for 1 ns; -- margem para garantir que DataOut se estabilize

      assert to_integer(unsigned(DataOut)) = test_vectors(i).expect
        report "ERRO no Teste " & integer'image(i) &
               ": obtido=" & integer'image(to_integer(unsigned(DataOut))) &
               ", esperado=" & integer'image(test_vectors(i).expect)
        severity error;

      report "OK no Teste " & integer'image(i) &
             ": Resultado correto = " & integer'image(to_integer(unsigned(DataOut)));

      -- Aguarda o ciclo S_DONE terminar para a FSM voltar a S_IDLE
      wait until done_o = '0';
      wait for Tclk;
    end loop;

    report "Todos os testes de exponenciação concluídos.";
    wait;
  end process;
end architecture tb;