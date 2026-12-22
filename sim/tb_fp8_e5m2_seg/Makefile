TOP_MODULE = tb_fp8_e5m2_seg
TB_CPP = $(TOP_MODULE).cpp
VERILATOR = verilator
OBJ_DIR = obj_dir
VLT_FILE = $(TOP_MODULE).vlt
ifeq ($(FAST_TEST),1)
FW ?= ../test_arrays/tb_vectors_e5m2.hex
TEST_COUNT ?= 1024
else
FW ?= ../test_arrays/full_test_vectors_e5m2.hex
TEST_COUNT ?= 65536
endif

# Cobertura y trazado
COV_DAT = coverage.dat
COV_INFO = coverage.info
COV_DIR = cov_html

# Flags de verilator (añadidas banderas de cobertura)
VFLAGS = \
	--cc \
	--exe \
	--build \
	--trace \
	--coverage-line \
	--coverage-toggle \
	--top-module $(TOP_MODULE) \
	$(VLT_FILE) \
	-f run.f

# Compilación
compile: 
	@echo "========================================"
	@echo "        Compilación del wrapper"
	@echo "========================================"
	@echo ""
	$(VERILATOR) $(VFLAGS) $(TB_CPP)
	@echo ""
	@echo " Compilación exitosa"
	@echo ""

# Ejecución de la simulación (genera coverage.dat)
run: compile
	@echo "Ejecutamos la compilación"
	./$(OBJ_DIR)/V$(TOP_MODULE) +FIRMWARE_PATH=$(FW) +NUM_TESTS=$(TEST_COUNT)
	@echo "Finalizada la ejecución de la compilación"

# Target para generar el reporte de cobertura HTML
coverage: run
	@echo "========================================"
	@echo "    Generando informe de cobertura"
	@echo "========================================"
	verilator_coverage --write-info $(COV_INFO) $(COV_DAT)
	genhtml $(COV_INFO) --output-directory $(COV_DIR)
	@echo "Informe listo en: $(COV_DIR)/index.html"

clear:
	rm -rf $(OBJ_DIR) $(COV_DAT) $(COV_INFO) $(COV_DIR) wave.vcd
	@echo "Archivos de la simulación y cobertura eliminados"