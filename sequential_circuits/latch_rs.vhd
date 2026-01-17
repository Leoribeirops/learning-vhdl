library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity latch_rs is
    Port (
        R, C, S   : in  STD_LOGIC;
        Q, nQ   : out STD_LOGIC);
end latch_rs;

architecture Behavioral of latch_rs is
    signal S_gated, R_gated: STD_LOGIC;
    signal Q_int, nQ_int: STD_LOGIC;
begin
    S_gated <= S and C;
    R_gated <= R and C;

    process(S_gated, R_gated, Q_int, nQ_int)
    begin
        Q_int <= not (R_gated or nQ_int);
        nQ_int <= not (S_gated or Q_int);
    end process;

    Q <= Q_int;
    nQ <= nQ_int;
end Behavioral;