clean:
	rm -rf work/
	rm -rf transcript
	rm -rf vsim.wlf

dff:
	make clean
	vlib work
	vcom -2008 src/dff.vhd
	vsim -gui -voptargs=+acc work.dff

barrelshifter:
	make clean
	vlib work
	vcom -2008 src/design/barrelshifter.vhd src/testbenches/tb_barrelshifter.vhd
	vsim -gui -voptargs=+acc work.tb_barrelshifter

top:
	make clean
	vlib work
	vcom -2008 src/adder.vhd src/alu_control.vhd src/alu.vhd src/control_unit.vhd src/data_mem.vhd src/dff.vhd src/imem.vhd src/imm_gen.vhd src/reg_file.vhd src/top.vhd
	vsim -gui -voptargs=+acc work.top