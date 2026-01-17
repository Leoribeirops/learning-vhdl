library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity FSM_Controller is
    Port (
        clk      : in  STD_LOGIC;
        reset    : in  STD_LOGIC;
        start    : in  STD_LOGIC;
        data_in  : in  STD_LOGIC_VECTOR(7 downto 0);
        data_out : out STD_LOGIC_VECTOR(7 downto 0);
        done     : out STD_LOGIC
    );
end FSM_Controller;

architecture Behavioral of FSM_Controller is
    type state_type is (S0, S1, S2, S3, S4, S5, S6);
    signal state : state_type := S0;

    signal R0, R1, R2, R3 : STD_LOGIC_VECTOR(7 downto 0);
begin

    process(clk, reset)
    begin
        if reset = '1' then
            state <= S0;
            R0 <= (others => '0');
            R1 <= (others => '0');
            R2 <= (others => '0');
            R3 <= (others => '0');
            data_out <= (others => '0');
            done <= '0';
        elsif rising_edge(clk) then
            case state is
                when S0 =>
                    done <= '0';
                    if start = '1' then
                        state <= S1;
                    end if;

                when S1 =>
                    R0 <= data_in;  -- lê dado1
                    state <= S2;

                when S2 =>
                    R1 <= data_in;  -- lê dado2
                    state <= S3;

                when S3 =>
                    R2 <= data_in;  -- lê dado3
                    state <= S4;

                when S4 =>
                    R3 <= std_logic_vector(unsigned(R0) + unsigned(R1)); -- soma
                    state <= S5;

                when S5 =>
                    R3 <= '0' & R3(7 downto 1); -- shift right
                    state <= S6;

                when S6 =>
                    data_out <= R3;
                    done <= '1';
                    -- Permanece em S6 até reset
            end case;
        end if;
    end process;

end Behavioral;
