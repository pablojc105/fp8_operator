#include "Vtb_fp8_e4m3_seg.h"
#include "verilated_vcd_c.h"
#include "verilated_cov.h"
#include "verilated.h"
#include <stdio.h>

int main(int argc, char **argv) {
    Verilated::commandArgs(argc, argv);
    Vtb_fp8_e4m3_seg *dut = new Vtb_fp8_e4m3_seg;
    
    // --- Inicializa el trazado ---
    Verilated::traceEverOn(true);
    VerilatedVcdC *tfp = new VerilatedVcdC;
    dut->trace(tfp, 99);              // profundidad de jerarquía
    tfp->open("wave.vcd");            // archivo de salida

    vluint64_t sim_time = 0;
    const vluint64_t MAX_TIME = 150000;

    dut->clk_i = 0;
    dut->rst_ni = 0;
    int extra_cycles = -1;

    while (!Verilated::gotFinish() && sim_time < MAX_TIME) {
        if (dut->done_o == 1 && extra_cycles == -1) {
            extra_cycles = 2;
        }

        // Reset durante los primeros 5 ciclos
        if (sim_time == 5) {
            dut->rst_ni = 1;
        }

        // Toggle clock
        dut->clk_i = !dut->clk_i;

        // Evalúa el diseño
        dut->eval();

        tfp->dump(sim_time);  // <-- vuelca el estado actual

        sim_time++;

        if (extra_cycles > 0) {
            extra_cycles--;
            if (extra_cycles == 0) {
                break;
            }
        }
    }

    if (Verilated::gotFinish()) {
        printf("Simulation ended successfully at time %llu\n",
               static_cast<unsigned long long>(sim_time));
    } else if (sim_time >= MAX_TIME) {
        printf("Simulation ended after reaching MAX_TIME=%llu\n",
               static_cast<unsigned long long>(MAX_TIME));
    }
    #if VM_COVERAGE
        Verilated::threadContextp()->coveragep()->write("coverage.dat");
    #endif
    tfp->close();              // cierra el VCD
    delete dut;
    return 0;
}