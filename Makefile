.DEFAULT_GOAL := help

.PHONY: help compile sim run coverage clean \
	compile-e4m3 compile-e4m3-seg compile-e5m2 compile-e5m2-seg \
	sim-e4m3 sim-e4m3-seg sim-e5m2 sim-e5m2-seg \
	coverage-e4m3 coverage-e4m3-seg coverage-e5m2 coverage-e5m2-seg \
	clean-e4m3 clean-e4m3-seg clean-e5m2 clean-e5m2-seg

help:
	@printf '%s\n' \
		'Simulation targets:' \
		'  make compile             Build all four testbenches' \
		'  make sim                 Build and run all four testbenches' \
		'  make sim-e4m3            Run the E4M3 combinational testbench' \
		'  make sim-e4m3-seg        Run the E4M3 registered testbench' \
		'  make sim-e5m2            Run the E5M2 combinational testbench' \
		'  make sim-e5m2-seg        Run the E5M2 registered testbench' \
		'  make coverage            Run all testbenches and generate coverage' \
		'  make clean               Remove simulation build outputs'

compile: compile-e4m3 compile-e4m3-seg compile-e5m2 compile-e5m2-seg
sim: sim-e4m3 sim-e4m3-seg sim-e5m2 sim-e5m2-seg
run: sim
coverage: coverage-e4m3 coverage-e4m3-seg coverage-e5m2 coverage-e5m2-seg
clean: clean-e4m3 clean-e4m3-seg clean-e5m2 clean-e5m2-seg

compile-e4m3:
	$(MAKE) -C sim/tb_fp8_e4m3 compile
compile-e4m3-seg:
	$(MAKE) -C sim/tb_fp8_e4m3_seg compile
compile-e5m2:
	$(MAKE) -C sim/tb_fp8_e5m2 compile
compile-e5m2-seg:
	$(MAKE) -C sim/tb_fp8_e5m2_seg compile

sim-e4m3:
	$(MAKE) -C sim/tb_fp8_e4m3 run
sim-e4m3-seg:
	$(MAKE) -C sim/tb_fp8_e4m3_seg run
sim-e5m2:
	$(MAKE) -C sim/tb_fp8_e5m2 run
sim-e5m2-seg:
	$(MAKE) -C sim/tb_fp8_e5m2_seg run

coverage-e4m3:
	$(MAKE) -C sim/tb_fp8_e4m3 coverage
coverage-e4m3-seg:
	$(MAKE) -C sim/tb_fp8_e4m3_seg coverage
coverage-e5m2:
	$(MAKE) -C sim/tb_fp8_e5m2 coverage
coverage-e5m2-seg:
	$(MAKE) -C sim/tb_fp8_e5m2_seg coverage

clean-e4m3:
	$(MAKE) -C sim/tb_fp8_e4m3 clear
clean-e4m3-seg:
	$(MAKE) -C sim/tb_fp8_e4m3_seg clear
clean-e5m2:
	$(MAKE) -C sim/tb_fp8_e5m2 clear
clean-e5m2-seg:
	$(MAKE) -C sim/tb_fp8_e5m2_seg clear
