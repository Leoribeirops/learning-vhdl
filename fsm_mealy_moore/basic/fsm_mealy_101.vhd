library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity dff is
    Port (
        clk : in std_logic;
        rst : in std_logic;
        d   : in std_logic;
        q   : out std_logic
    );
end dff;

architecture Behavioral of dff is
    signal q_reg : std_logic := '0';
begin
    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                q_reg <= '0';
            else
                q_reg <= d;
            end if;
        end if;
    end process;
    q <= q_reg;
end Behavioral;


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity fsm_mealy_101 is
    Port (
        clk : in std_logic;
        rst : in std_logic;
        x   : in std_logic;
        z   : out std_logic
    );
end fsm_mealy_101;

architecture Structural of fsm_mealy_101 is

    -- Componente Flip-Flop D
    component dff
        Port (
            clk : in std_logic;
            rst : in std_logic;
            d   : in std_logic;
            q   : out std_logic
        );
    end component;

    -- Sinais internos
    signal q0, q1 : std_logic; -- Estado atual
    signal d0, d1 : std_logic; -- Próximo estado
    signal not_q0, not_q1, not_x : std_logic;

begin

    -- Portas NOT
    not_q0 <= not q0;
    not_q1 <= not q1;
    not_x  <= not x;

    -- Equações de próximo estado (Mealy)
    d1 <= (not_q1 and q0 and x) or (q1 and not_q0 and x);
    d0 <= (not_q1 and not_q0 and x) or (q1 and q0 and not_x);

    -- Saída Mealy com processo combinacional
    process(q1, q0, x)
    begin
        if (q1 = '1' and q0 = '0' and x = '1') then
            z <= '1';
        else
            z <= '0';
        end if;
    end process;

    -- Flip-flops D
    ff0: dff port map(clk => clk, rst => rst, d => d0, q => q0);
    ff1: dff port map(clk => clk, rst => rst, d => d1, q => q1);

end Structural;
