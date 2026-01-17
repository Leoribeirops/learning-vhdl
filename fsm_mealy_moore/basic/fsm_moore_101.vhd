library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity fsm_moore_101 is
    Port (
        clk : in std_logic;
        rst : in std_logic;
        x   : in std_logic;
        z   : out std_logic
    );
end fsm_moore_101;

architecture Behavioral of fsm_moore_101 is
    type state_type is (S0, S1, S2, S3);
    signal current_state, next_state : state_type := S0;
begin

    -- Transição de estado com reset síncrono
    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                current_state <= S0;
            else
                current_state <= next_state;
            end if;
        end if;
    end process;

    -- Lógica de transição
    process(current_state, x)
    begin
        case current_state is
            when S0 =>
                if x = '1' then
                    next_state <= S1;
                else
                    next_state <= S0;
                end if;
            when S1 =>
                if x = '0' then
                    next_state <= S2;
                else
                    next_state <= S1;
                end if;
            when S2 =>
                if x = '1' then
                    next_state <= S3;
                else
                    next_state <= S0;
                end if;
            when S3 =>
                -- Após detectar "101", volta ao início
                if x = '1' then
                    next_state <= S1;
                else
                    next_state <= S0;
                end if;
        end case;
    end process;

    -- Saída de Moore: depende apenas do estado atual
    z <= '1' when current_state = S3 else '0';

end Behavioral;
