library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

library ieee;
use ieee.std_logic_1164.all;

entity mux2_1 is
  generic ( N : integer := 8 );
  port (
    sel : in  std_logic;
    a   : in  std_logic_vector(N-1 downto 0);
    b   : in  std_logic_vector(N-1 downto 0);
    y   : out std_logic_vector(N-1 downto 0)
  );
end entity mux2_1;

architecture rtl of mux2_1 is
begin
  y <= a when sel = '0' else b;
end architecture rtl;

-- =========================
-- mux4_1.vhdl 
-- =========================
library ieee;
use ieee.std_logic_1164.all;

entity mux4_1 is
  generic ( N : integer := 8 );
  port (
    sel : in  std_logic_vector(1 downto 0);
    d0  : in  std_logic_vector(N-1 downto 0);
    d1  : in  std_logic_vector(N-1 downto 0);
    d2  : in  std_logic_vector(N-1 downto 0);
    d3  : in  std_logic_vector(N-1 downto 0);
    y   : out std_logic_vector(N-1 downto 0)
  );
end entity mux4_1;

architecture rtl of mux4_1 is
begin
  with sel select
    y <= d0 when "00",
         d1 when "01",
         d2 when "10",
         d3 when "11",
         (others => '0') when others;
end architecture rtl;


-- =========================
-- Registrador com enable e reset assíncrono ativo em 0
-- =========================
library ieee;
use ieee.std_logic_1164.all;

entity registrador is
  generic ( N : integer := 8 );
  port (
    clk   : in  std_logic;
    rst_n : in  std_logic;
    en    : in  std_logic;
    d     : in  std_logic_vector(N-1 downto 0);
    q     : out std_logic_vector(N-1 downto 0)
  );
end entity registrador;
architecture rtl of registrador is
  signal r : std_logic_vector(N-1 downto 0);
begin
  process(clk, rst_n)
  begin
    if rst_n = '0' then
      r <= (others => '0');
    elsif rising_edge(clk) then
      if en = '1' then
        r <= d;
      end if;
    end if;
  end process;
  q <= r;
end architecture rtl;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity soma_sub is
  generic ( N : integer := 8 );
  port (
    a   : in  std_logic_vector(N-1 downto 0);
    b   : in  std_logic_vector(N-1 downto 0);
    sub : in  std_logic; -- 0: a+b ; 1: a-b
    s   : out std_logic_vector(N-1 downto 0)
  );
end entity soma_sub;

architecture rtl of soma_sub is
begin
  s <= std_logic_vector(unsigned(a) - unsigned(b)) when sub = '1'
       else std_logic_vector(unsigned(a) + unsigned(b));
end architecture rtl;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity SomaNTop is
  generic ( N : integer := 8 );
  port (
    clk     : in  std_logic;
    rst_n   : in  std_logic;
    start   : in  std_logic;
    DataIn  : in  std_logic_vector(N-1 downto 0);
    DataOut : out std_logic_vector(N-1 downto 0);
    done_o  : out std_logic
  );
end entity SomaNTop;

architecture rtl of SomaNTop is
  -- Registradores
  signal R0, R1, R2, R3 : std_logic_vector(N-1 downto 0);

  -- Sinais de controle para os MUX 2:1 (0: DataIn, 1: soma_out)
  signal sel_R0, sel_R1, sel_R2, sel_R3 : std_logic;
  signal mux2_out_R0, mux2_out_R1, mux2_out_R2, mux2_out_R3 : std_logic_vector(N-1 downto 0);
  signal enR0, enR1, enR2, enR3 : std_logic;

  -- Sinais para os MUX 4:1 (entradas do somador via regs)
  signal m4A_out, m4B_out : std_logic_vector(N-1 downto 0);
  signal sel4_A, sel4_B : std_logic_vector(1 downto 0);

  -- =========================================================================
  -- NOVOS SINAIS PARA CORRIGIR O BUG
  -- =========================================================================
  -- Tipo para controlar a fonte de dados do somador
  type t_adder_src is (SRC_FROM_REGS, SRC_CONST_ZERO, SRC_CONST_ONE);
  signal src_A, src_B : t_adder_src;

  -- Sinais que efetivamente entram no somador, após a multiplexação
  signal adder_in_A, adder_in_B : std_logic_vector(N-1 downto 0);
  -- =========================================================================

  -- Saída do somador/subtrator
  signal soma_out : std_logic_vector(N-1 downto 0);
  signal sub_n : std_logic;

  -- FSM
  type state_t is (S_IDLE, S_LOAD_BASE, S_LOAD_MULT, S_INIT_REGS, S_CHECK, S_SUM, S_INCREMENT, S_DONE);
  signal st, st_n : state_t;

  -- Predicado do laço
  signal R1_eq_R3 : std_logic;

  -- Constantes
  constant CONST_ZERO : std_logic_vector(N-1 downto 0) := (others => '0');
  constant CONST_ONE  : std_logic_vector(N-1 downto 0) := std_logic_vector(to_unsigned(1, N));

begin
  -- =========================
  -- DATAPATH
  -- =========================

  -- MUX 2:1 de entrada de cada registrador
  u_m2_r0: entity work.mux2_1 generic map(N) port map(sel => sel_R0, a => DataIn, b => soma_out, y => mux2_out_R0);
  u_m2_r1: entity work.mux2_1 generic map(N) port map(sel => sel_R1, a => DataIn, b => soma_out, y => mux2_out_R1);
  u_m2_r2: entity work.mux2_1 generic map(N) port map(sel => sel_R2, a => DataIn, b => soma_out, y => mux2_out_R2);
  u_m2_r3: entity work.mux2_1 generic map(N) port map(sel => sel_R3, a => DataIn, b => soma_out, y => mux2_out_R3);

  -- Registradores
  u_r0: entity work.registrador generic map(N) port map(clk => clk, rst_n => rst_n, en => enR0, d => mux2_out_R0, q => R0);
  u_r1: entity work.registrador generic map(N) port map(clk => clk, rst_n => rst_n, en => enR1, d => mux2_out_R1, q => R1);
  u_r2: entity work.registrador generic map(N) port map(clk => clk, rst_n => rst_n, en => enR2, d => mux2_out_R2, q => R2);
  u_r3: entity work.registrador generic map(N) port map(clk => clk, rst_n => rst_n, en => enR3, d => mux2_out_R3, q => R3);

  -- MUX 4:1 para selecionar qual registrador vai para o somador
  u_m4_a: entity work.mux4_1 generic map(N) port map(sel => sel4_A, d0 => R0, d1 => R1, d2 => R2, d3 => R3, y => m4A_out);
  u_m4_b: entity work.mux4_1 generic map(N) port map(sel => sel4_B, d0 => R0, d1 => R1, d2 => R2, d3 => R3, y => m4B_out);

  -- =========================================================================
  -- LÓGICA DE MUX CORRIGIDA PARA AS ENTRADAS DO SOMADOR
  -- =========================================================================
  with src_A select
    adder_in_A <= m4A_out      when SRC_FROM_REGS,
                  CONST_ZERO   when SRC_CONST_ZERO,
                  CONST_ONE    when SRC_CONST_ONE;

  with src_B select
    adder_in_B <= m4B_out      when SRC_FROM_REGS,
                  CONST_ZERO   when SRC_CONST_ZERO,
                  CONST_ONE    when SRC_CONST_ONE;
  -- =========================================================================

  -- Somador/Subtrator 
  u_add: entity work.soma_sub generic map(N) port map(a => adder_in_A, b => adder_in_B, sub => sub_n, s => soma_out);

  -- Saídas e Sinais de Controle
  DataOut <= R2;
  R1_eq_R3 <= '1' when R1 = R3 else '0';
  done_o <= '1' when st = S_DONE else '0';

  -- =========================
  -- CONTROL UNIT (FSM)
  -- =========================

  process(clk, rst_n)
  begin
    if rst_n = '0' then
      st <= S_IDLE;
    elsif rising_edge(clk) then
      st <= st_n;
    end if;
  end process;

  process(st, start, R1_eq_R3)
  begin
    st_n <= st;
    case st is
      when S_IDLE => if start = '1' then st_n <= S_LOAD_BASE; end if;
      when S_LOAD_BASE => st_n <= S_LOAD_MULT;
      when S_LOAD_MULT => st_n <= S_INIT_REGS;
      when S_INIT_REGS => st_n <= S_CHECK;
      when S_CHECK => if R1_eq_R3 = '1' then st_n <= S_DONE; else st_n <= S_SUM; end if;
      when S_SUM => st_n <= S_INCREMENT;
      when S_INCREMENT => st_n <= S_CHECK;
      when S_DONE => st_n <= S_IDLE;
    end case;
  end process;

  process(st)
  begin
    -- Valores padrão
    enR0 <= '0'; enR1 <= '0'; enR2 <= '0'; enR3 <= '0';
    sel_R0 <= '0'; sel_R1 <= '0'; sel_R2 <= '1'; sel_R3 <= '1';
    sel4_A <= "00"; sel4_B <= "00";
    sub_n <= '0';
    src_A <= SRC_FROM_REGS; -- Padrão: usa saída dos MUX 4:1
    src_B <= SRC_FROM_REGS; -- Padrão: usa saída dos MUX 4:1

    case st is
      when S_IDLE => null;

      when S_LOAD_BASE =>
        sel_R0 <= '0';
        enR0 <= '1';

      when S_LOAD_MULT =>
        sel_R1 <= '0';
        enR1 <= '1';

      when S_INIT_REGS =>
        -- R2 <= 0, R3 <= 0. Fazemos 0+0 no somador.
        src_A <= SRC_CONST_ZERO; -- Seleciona a constante 0 para a entrada A
        src_B <= SRC_CONST_ZERO; -- Seleciona a constante 0 para a entrada B
        sel_R2 <= '1';
        sel_R3 <= '1';
        enR2 <= '1'; -- Agora o enable será ativado corretamente
        enR3 <= '1'; -- Agora o enable será ativado corretamente

      when S_CHECK => null;

      when S_SUM =>
        -- R2 <= R2 + R0
        src_A <= SRC_FROM_REGS; -- Usa registradores
        src_B <= SRC_FROM_REGS; -- Usa registradores
        sel4_A <= "10"; -- Seleciona R2
        sel4_B <= "00"; -- Seleciona R0
        sel_R2 <= '1';
        enR2 <= '1';

      when S_INCREMENT =>
        -- R3 <= R3 + 1
        src_A <= SRC_FROM_REGS; -- Usa registrador R3
        src_B <= SRC_CONST_ONE; -- Usa a constante 1
        sel4_A <= "11"; -- Seleciona R3
        sel_R3 <= '1';
        enR3 <= '1';

      when S_DONE => null;
    end case;
  end process;

end architecture rtl;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ExpoTop is
  generic ( N : integer := 16 );
  port (
    clk     : in  std_logic;
    rst_n   : in  std_logic;
    start   : in  std_logic;
    DataIn  : in  std_logic_vector(N-1 downto 0);
    DataOut : out std_logic_vector(N-1 downto 0);
    done_o  : out std_logic
  );
end entity ExpoTop;

architecture rtl of ExpoTop is
  component SomaNTop is
    generic ( N : integer := 16 );
    port (
      clk     : in  std_logic;
      rst_n   : in  std_logic;
      start   : in  std_logic;
      DataIn  : in  std_logic_vector(N-1 downto 0);
      DataOut : out std_logic_vector(N-1 downto 0);
      done_o  : out std_logic
    );
  end component;

  type state_t is (
    S_IDLE, S_LOAD_BASE, S_LOAD_EXPO, S_INIT,
    S_CHECK_LOOP,
    S_START_MULT, S_LOAD_MULT_A, S_LOAD_MULT_B, S_WAIT_MULT,
    S_GET_RESULT, S_DONE
  );
  signal st, st_n : state_t;

  signal base_reg   : std_logic_vector(N-1 downto 0);
  signal expo_reg   : std_logic_vector(N-1 downto 0);
  signal result_reg : std_logic_vector(N-1 downto 0);

  signal mult_start : std_logic;
  signal mult_done  : std_logic;
  signal mult_DataIn: std_logic_vector(N-1 downto 0);
  signal mult_result: std_logic_vector(N-1 downto 0);

  constant CONST_ONE  : std_logic_vector(N-1 downto 0) := std_logic_vector(to_unsigned(1, N));

begin
  U_MULT: SomaNTop
    generic map ( N => N )
    port map (
      clk     => clk,
      rst_n   => rst_n,
      start   => mult_start,
      DataIn  => mult_DataIn,
      DataOut => mult_result,
      done_o  => mult_done
    );

  DataOut <= result_reg;
  done_o  <= '1' when st = S_DONE else '0';

  -- PROCESSO 1: Lógica combinacional
  process(st, start, mult_done, expo_reg)
  begin
    st_n <= st;
    mult_start <= '0';
    mult_DataIn <= (others => 'Z');

    case st is
      when S_IDLE => if start = '1' then st_n <= S_LOAD_BASE; end if;
      when S_LOAD_BASE => st_n <= S_LOAD_EXPO;
      when S_LOAD_EXPO => st_n <= S_INIT;
      when S_INIT => st_n <= S_CHECK_LOOP;
      when S_CHECK_LOOP =>
        -- CONDIÇÃO DE LAÇO CORRIGIDA: continua se expoente for maior que 1
        if unsigned(expo_reg) > 1 then
          st_n <= S_START_MULT;
        else
          st_n <= S_DONE; -- Termina se expoente for 1 ou 0
        end if;
      when S_START_MULT => mult_start <= '1'; st_n <= S_LOAD_MULT_A;
      when S_LOAD_MULT_A => mult_DataIn <= result_reg; st_n <= S_LOAD_MULT_B;
      when S_LOAD_MULT_B => mult_DataIn <= base_reg; st_n <= S_WAIT_MULT;
      when S_WAIT_MULT => if mult_done = '1' then st_n <= S_GET_RESULT; else st_n <= S_WAIT_MULT; end if;
      when S_GET_RESULT => st_n <= S_CHECK_LOOP;
      when S_DONE => if start = '0' then st_n <= S_IDLE; end if;
    end case;
  end process;

  -- PROCESSO 2: Registro de estado (síncrono)
  process(clk, rst_n)
  begin
    if rst_n = '0' then st <= S_IDLE;
    elsif rising_edge(clk) then st <= st_n;
    end if;
  end process;

  -- PROCESSO 3: Registradores de dados (síncrono)
  process(clk, rst_n)
  begin
    if rst_n = '0' then
      base_reg   <= (others => '0');
      expo_reg   <= (others => '0');
      result_reg <= (others => '0');
    elsif rising_edge(clk) then
      case st is
        when S_LOAD_BASE =>
          base_reg <= DataIn;
        when S_LOAD_EXPO =>
          expo_reg <= DataIn;
        when S_INIT =>
          -- LÓGICA DE INICIALIZAÇÃO CORRIGIDA: não decrementa o expoente aqui
          if unsigned(expo_reg) = 0 then
            result_reg <= CONST_ONE; -- base^0 = 1
          else
            result_reg <= base_reg; -- base^1 ou maior, começa com a base
          end if;
        when S_GET_RESULT =>
          -- LÓGICA DE DECREMENTO CORRIGIDA: acontece somente aqui
          result_reg <= mult_result;
          expo_reg   <= std_logic_vector(unsigned(expo_reg) - 1);
        when others =>
          null;
      end case;
    end if;
  end process;

end architecture rtl;