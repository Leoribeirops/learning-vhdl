onerror {quit -f}
vlib work
vlog -work work REG_GEN.vo
vlog -work work REG_GEN.vt
vsim -novopt -c -t 1ps -L cycloneiv_ver -L altera_ver -L altera_mf_ver -L 220model_ver -L sgate work.REG_GEN_vlg_vec_tst
vcd file -direction REG_GEN.msim.vcd
vcd add -internal REG_GEN_vlg_vec_tst/*
vcd add -internal REG_GEN_vlg_vec_tst/i1/*
add wave /*
run -all
