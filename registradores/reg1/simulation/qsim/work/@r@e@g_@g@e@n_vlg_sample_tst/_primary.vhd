library verilog;
use verilog.vl_types.all;
entity REG_GEN_vlg_sample_tst is
    port(
        A               : in     vl_logic_vector(0 downto 0);
        CL              : in     vl_logic;
        clock           : in     vl_logic;
        LD              : in     vl_logic;
        sampler_tx      : out    vl_logic
    );
end REG_GEN_vlg_sample_tst;
