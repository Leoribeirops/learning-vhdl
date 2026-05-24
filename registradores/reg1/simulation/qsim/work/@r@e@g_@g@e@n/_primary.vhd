library verilog;
use verilog.vl_types.all;
entity REG_GEN is
    port(
        clock           : in     vl_logic;
        LD              : in     vl_logic;
        CL              : in     vl_logic;
        A               : in     vl_logic_vector(0 downto 0);
        S               : out    vl_logic_vector(0 downto 0)
    );
end REG_GEN;
