-- LD = '1'
-- SEL_WR = "00" → grava no registrador 0
-- SEL_WR = "01" → grava no registrador 1
-- SEL_WR = "10" → grava no registrador 2
-- SEL_WR = "11" → grava no registrador 3

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity REG_GEN is
    generic (
        N : integer := 4
    );
    port (
        clock : in  std_logic;
        LD    : in  std_logic;
        CL    : in  std_logic;
        A     : in  std_logic_vector(N-1 downto 0);
        S     : out std_logic_vector(N-1 downto 0)
    );
end REG_GEN;

architecture COMP of REG_GEN is
    signal MS : std_logic_vector(N-1 downto 0);
begin

    process(clock, CL)
    begin
        if CL = '1' then
            MS <= (others => '0');

        elsif rising_edge(clock) then
            if LD = '1' then
                MS <= A;
            end if;
        end if;
    end process;

    S <= MS;

end COMP;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity BANCO_REG_4x4 is
    port (
        clock  : in  std_logic;
        CL     : in  std_logic;
        LD     : in  std_logic;

        SEL_WR : in  std_logic_vector(1 downto 0);
        SEL_RD : in  std_logic_vector(1 downto 0);

        A      : in  std_logic_vector(3 downto 0);
        S      : out std_logic_vector(3 downto 0)
    );
end BANCO_REG_4x4;

architecture estrutural of BANCO_REG_4x4 is

    component REG_GEN is
        generic (
            N : integer := 4
        );
        port (
            clock : in  std_logic;
            LD    : in  std_logic;
            CL    : in  std_logic;
            A     : in  std_logic_vector(N-1 downto 0);
            S     : out std_logic_vector(N-1 downto 0)
        );
    end component;

    signal LD0, LD1, LD2, LD3 : std_logic;

    signal S0, S1, S2, S3 : std_logic_vector(3 downto 0);

begin

    -- Decodificador de escrita
    LD0 <= LD when SEL_WR = "00" else '0';
    LD1 <= LD when SEL_WR = "01" else '0';
    LD2 <= LD when SEL_WR = "10" else '0';
    LD3 <= LD when SEL_WR = "11" else '0';

    -- Registrador 0
    Reg_0 : REG_GEN
        generic map (
            N => 4
        )
        port map (
            clock => clock,
            LD    => LD0,
            CL    => CL,
            A     => A,
            S     => S0
        );

    -- Registrador 1
    Reg_1 : REG_GEN
        generic map (
            N => 4
        )
        port map (
            clock => clock,
            LD    => LD1,
            CL    => CL,
            A     => A,
            S     => S1
        );

    -- Registrador 2
    Reg_2 : REG_GEN
        generic map (
            N => 4
        )
        port map (
            clock => clock,
            LD    => LD2,
            CL    => CL,
            A     => A,
            S     => S2
        );

    -- Registrador 3
    Reg_3 : REG_GEN
        generic map (
            N => 4
        )
        port map (
            clock => clock,
            LD    => LD3,
            CL    => CL,
            A     => A,
            S     => S3
        );

    -- Multiplexador de leitura
    with SEL_RD select
        S <= S0 when "00",
             S1 when "01",
             S2 when "10",
             S3 when "11",
             (others => '0') when others;

end estrutural;