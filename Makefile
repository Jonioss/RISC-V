PROGRAM ?= programs/program.hex

clean:
	rm -rf work/
	rm -rf transcript
	rm -rf vsim.wlf

dff:
	make clean
	vlib work
	vcom -2008 src/design/dff.vhd
	vsim -gui -voptargs=+acc work.dff

barrelshifter:
	make clean
	vlib work
	vcom -2008 src/design/barrelshifter.vhd src/testbenches/tb_barrelshifter.vhd
	vsim -gui -voptargs=+acc work.tb_barrelshifter

pc:
	make clean
	vlib work
	vcom -2008 src/design/adder.vhd src/design/dff.vhd src/testbenches/tb_pc.vhd
	vsim -gui -voptargs=+acc work.tb_pc

alu:
	make clean
	vlib work
	vcom -2008 src/design/barrelshifter.vhd src/design/alu.vhd src/testbenches/tb_alu.vhd
	vsim -gui -voptargs=+acc work.tb_alu

data_mem:
	make clean
	vlib work
	vcom -2008 src/design/data_mem.vhd src/testbenches/tb_data_mem.vhd
	vsim -gui -voptargs=+acc work.tb_data_mem

imem:
	make clean
	vlib work
	vcom -2008 src/design/imem.vhd src/testbenches/tb_imem.vhd
	vsim -gui -voptargs=+acc work.tb_imem

reg_file:
	make clean
	vlib work
	vcom -2008 src/design/reg_file.vhd src/testbenches/tb_reg_file.vhd
	vsim -gui -voptargs=+acc work.tb_reg_file

top_sc:
	make clean
	vlib work
	vcom -2008 src/design/riscv_pkg.vhd src/design/branch_logic_unit.vhd src/design/barrelshifter.vhd src/design/adder.vhd src/design/alu_control.vhd src/design/alu.vhd src/design/control_unit.vhd src/design/data_mem.vhd src/design/dff.vhd src/design/imem.vhd src/design/imm_gen.vhd src/design/reg_file.vhd src/design/top.vhd src/testbenches/tb_riscv_sc.vhd
	vsim -gui -voptargs=+acc -GFILENAME=$(PROGRAM) work.tb_riscv_sc

top_v1_3_sc:
	make clean
	vlib work
	vcom -2008 src/design/riscv_pkg.vhd src/design/barrelshifter.vhd src/design/adder.vhd src/design/alu_control.vhd src/design/alu.vhd src/design/control_unit.vhd src/design/data_mem.vhd src/design/dff.vhd src/design/imem.vhd src/design/imm_gen.vhd src/design/reg_file.vhd src/design/top.vhd src/testbenches/tb_riscv_v1_3_sc.vhd
	vsim -gui -voptargs=+acc work.tb_riscv_v1_3_sc
