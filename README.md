[![CI](https://github.com/pablojc105/fp8_operator/actions/workflows/ci.yml/badge.svg)](https://github.com/pablojc105/fp8_operator/actions/workflows/ci.yml)

# FP8 Hardware Adders

🇬🇧 English · [🇪🇸 Español](#operadores-de-suma-fp8-en-hardware)

SystemVerilog FP8 adders (E4M3 and E5M2), each in a combinational and a
one-stage pipelined version. They were designed, verified against a Python
golden model, characterized with an open-source flow on SkyWater 130 nm, and
integrated as a coprocessor in the X-HEEP RISC-V SoC. The work is the practical
part of a Master's thesis (see [Thesis and citation](#thesis-and-citation)).

## Highlights

- Four RTL operators: `E4M3` and `E5M2`, combinational and `_seg` (pipelined).
- Reduced-width Kogge–Stone adders/subtractors written explicitly instead of
  relying on the synthesis tool's `+` / `-` mapping.
- Full IEEE-754-style rules for NaN, infinities (E5M2), subnormals, sticky bit
  and round-to-nearest-even (RNE); saturation to the largest finite value in
  E4M3.
- Bit-exact verification against a Python reference model, with 100 % line
  coverage on the designed modules.
- Open-source flow end to end: Verilator, Yosys, OpenSTA, SkyWater 130 nm.
- Integration as a custom-instruction coprocessor in X-HEEP through the
  CORE-V eXtension Interface (CV-X-IF).

## Design scope

The operators accept two 8-bit FP8 operands and produce their sum:

| Format | Encoding | Format-specific behavior |
| --- | --- | --- |
| E4M3 | 1 sign bit, 4 exponent bits, 3 fraction bits | Recognizes NaN and saturates overflow to the largest finite value. |
| E5M2 | 1 sign bit, 5 exponent bits, 2 fraction bits | Recognizes NaN and infinities; overflow produces infinity. |

Each format has two implementations:

| Module | Organization |
| --- | --- |
| [`fp8_e4m3_adder`](hw/rtl/fp8_e4m3_adder.sv) | Combinational E4M3 |
| [`fp8_e4m3_adder_seg`](hw/rtl/fp8_e4m3_adder_seg.sv) | E4M3 with a pipeline register |
| [`fp8_e5m2_adder`](hw/rtl/fp8_e5m2_adder.sv) | Combinational E5M2 |
| [`fp8_e5m2_adder_seg`](hw/rtl/fp8_e5m2_adder_seg.sv) | E5M2 with a pipeline register |

Interface: `a_i[7:0]`, `b_i[7:0]`, `sum_o[7:0]` and an active-low `rst_ni`.
The `_seg` variants add `clk_i`.

## Datapath

At a high level, the implementations:

1. Decode sign, exponent, and fraction, and identify zero and special values.
2. Compare exponents and align significands. The implicit bit is included for
   normal values, and discarded bits are summarized in a *sticky* bit.
3. Add or subtract the significands according to the operand signs, reusing
   reduced-width Kogge–Stone adders/subtractors.
4. Normalize the result with a leading-one detector and round it before
   repacking the FP8 result.
5. Apply each format's rules for NaN, infinity, subnormals, and overflow.

Design decisions:

- **Larger operand first.** The operand with the larger magnitude is selected so
  that effective subtraction never produces a two's-complement result.
- **Rounding.** Guard, round and sticky bits drive RNE with
  `round_up = G & (S | R | LSB)`. A rounding carry increments the exponent.
- **Adder choice.** Ripple-carry, Brent–Kung and Kogge–Stone were compared on
  logic depth, area and fan-out; Kogge–Stone was chosen for its `O(log₂ N)`
  depth. For 8-bit operands the prefix network has 3 levels with fan-out 2.
- **Per-format datapaths.** The exponent subtractor and the leading-one detector
  are specialized for each format, because the exponent and significand widths
  differ (the E4M3 exponent subtraction needs two levels, E5M2 needs three).

The modules without the `_seg` suffix are combinational and have no clock
input. The `_seg` variants register operands and intermediate results after
the significand operation; normalization, rounding, and special-case selection
remain combinational after that register. This is one pipeline boundary
(one-cycle latency), not a `valid/ready` interface.

The cut point was chosen after analyzing logic depth: the delay is dominated by
the alignment barrel shifter and by the normalization + RNE rounding logic.
Registering right after the significand add/subtract splits the work between
the two cycles. Cutting before the adder or after normalization would leave one
stage clearly heavier than the other.

Helper modules are in [`hw/rtl/`](hw/rtl/). SystemVerilog testbenches are in
[`hw/tb/`](hw/tb/), and synthesis/timing scripts and reports are under
[`yosys/`](yosys/).

## Verification

- **Reference model.** The Python package [`fplib/`](fplib/) was extended with
  FP8 E4M3 and E5M2 classes (pack/unpack, NaN, infinity, subnormals,
  saturation). It generates the test vectors and expected results.
- **Directed tests** cover NaN detection and propagation, `±∞` handling
  (`∞ − ∞ → NaN`), subnormal operands, sticky-bit alignment, RNE ties, and
  overflow/saturation, checked on GTKWave traces.
- **Exhaustive tests.** `python python_scripts/gen_full_coverage_vectors.py`
  exports all 65,536 operand pairs and their expected sums for each format.
  The `.hex` files are loaded with `$readmemh`; use `make FAST_TEST=1 sim` to
  run the 1,024-pair randomized vectors instead.
- **Coverage.** Verilator is built with `--coverage-line` and
  `--coverage-toggle`, restricted to the DUT hierarchy. The report shows 100 %
  line coverage on all four adder variants.
- **Pipelined variants** were checked for identical behavior to the
  combinational ones with exactly one cycle of added latency.

## Synthesis results

Flow: Yosys (`read_slang`, `synth`, `flatten`, `dfflibmap`, `abc -dff -D 1`)
mapped to the `sky130_fd_sc_hd` typical-corner Liberty library (tt, 25 °C,
1.8 V), followed by static timing with OpenSTA. Results are post-synthesis
estimates; no place and route was done.

| Version | Cells | Area (µm²) | Logic levels | Delay (ns) | fMAX (MHz) |
| --- | ---: | ---: | ---: | ---: | ---: |
| E4M3 combinational | 276 | 1809.24 | 24 | 6.978 | 143.37 |
| E4M3 pipelined (`_seg`) | 308 | 2611.25 | 15 | 4.972 | 201.12 |
| E5M2 combinational | 258 | 1595.28 | 27 | 8.130 | 123.00 |
| E5M2 pipelined (`_seg`) | 335 | 2722.61 | 16 | 4.417 | 226.40 |

What the numbers show:

- Pipelining raises fMAX by about 1.4× (E4M3) and 1.8× (E5M2), and costs about
  +44 % and +71 % area respectively, partly from the added registers and partly
  because the tool can no longer optimize across the pipeline boundary.
- Unpipelined, E5M2 is slower than E4M3 (wider exponent path); pipelined, the
  order reverses.
- E5M2 uses more area in the pipelined version because of the extra NaN/infinity
  handling and the additional registered flags.
- The full reports are in [`yosys/`](yosys/). The thesis compares these figures
  with published 45 nm adders; because the nodes differ, treat that comparison
  as indicative only.

## SoC integration (X-HEEP, CV-X-IF)

As proof of concept, the **combinational** adders were integrated into X-HEEP
(through the GR-HEEP fork) as an `xif_copro` coprocessor attached to a
`cv32e40px` core:

- Two new R-type custom instructions in the `custom-0` opcode space (`0x2B`),
  one per format, handled by extending the coprocessor's package, predecoder
  and execution stage.
- Operands are taken from the least-significant byte of each source register,
  and the result is zero-extended to 32 bits. With the combinational adders
  the result is available in the same cycle (0 extra stall cycles).
- Software calls them through C inline assembly (`.insn r`).
- An end-to-end C test runs the instructions on the simulated SoC and compares
  the returned values with the `fplib` reference.

The pipelined variants were not integrated in the SoC. The integration files
and firmware are described in the thesis (chapters 3.5 and 4.1.5).
See the [X-HEEP integration repository](https://github.com/pablojc105/GR-HEEP-FP8-Acc/tree/fp8-xif-integration).

## Application and tool dependencies

| Tool | Purpose | Needed for |
| --- | --- | --- |
| Python 3.8+ | Runs the Python package and its tests. The package metadata declares NumPy and SciPy as dependencies. | Python library |
| Verilator | Builds and runs the SystemVerilog testbenches, including VCD tracing and coverage instrumentation. | RTL simulation |
| GNU Make and a C++ toolchain | Drive the simulation Makefiles and compile Verilator's generated simulator. | RTL simulation |
| Yosys with the `read_slang` frontend | Runs the synthesis scripts. They use the bundled SkyWater 130 nm Liberty file at `yosys/technology/sky130_fd_sc_hd__tt_025C_1v80.lib`. | Synthesis |
| GTKWave | Opens VCD waveform traces generated by the simulations; it is a viewer, not a simulation dependency. | Optional waveform inspection |
| `verilator_coverage` and `genhtml` | Produce HTML coverage reports through the simulation Makefiles' `coverage` target. | Optional coverage reports |
| pytest | Runs the Python tests; it is listed in the `dev` optional dependency group. | Optional Python tests |

## Running the simulations

From the repository root, the top-level Makefile delegates to the four
simulation Makefiles:

```sh
make sim-e4m3
make sim-e4m3-seg
make sim-e5m2
make sim-e5m2-seg
```

Use `make sim` to run all four, `make compile` to build them without running,
`make coverage` to generate their coverage reports, or `make clean` to remove
simulation build outputs.

## Continuous Integration

GitHub Actions runs `pytest`, Verilator lint, RTL simulations, and a 100% line
coverage gate. It does not cover synthesis, FPGA bitstreams, or ASIC flows.

Run the same checks locally with:

```sh
python -m pip install -e ".[dev]"
pytest
make sim-e4m3
make sim-e4m3-seg
make sim-e5m2
make sim-e5m2-seg
make coverage
```

## Python library and attribution

The [`fplib/`](fplib/) package retains the FP8 Python library that provides
this repository's software foundation. It is based on `fplib` by Skyworks
Solutions; the FP8 E4M3/E5M2 reference models used here were added as an
extension for the thesis. Its existing attribution notices and MIT license are
preserved in [`LICENSE`](LICENSE) (copyright FloatingPoint Contributors, 2025).
The work described here focuses on the RTL operators and their hardware
variants; the inherited Python code is not presented as a new hardware
implementation.

## Status and limitations

- Scope: FP8 addition in E4M3 and E5M2. There are no multipliers, dividers,
  FMA/MAC units or a general-purpose FPU.
- Synthesis and timing numbers depend on the cell library, corner and
  constraints used, and are post-synthesis estimates without place and route,
  parasitics or power analysis. They are not measurements of a fabricated chip.
- Verification is directed plus randomized (1,024 vectors) with 100 % **line**
  coverage. The full input space (2¹⁶ operand pairs per format) is not swept
  exhaustively in the reported results, and there is no formal verification or
  UVM environment (Verilator does not support UVM).
- Only the combinational adders were integrated in X-HEEP, as a proof of concept
  that uses the low byte of the 32-bit registers.

**Possible next steps:** FP8 multiply/FMA/MAC units, SIMD sub-word packing
(four FP8 operations per 32-bit register), other PDKs (IHP SG13G2, GF180MCU),
and LLVM/GCC support to replace inline assembly.

## Thesis and citation

This repository is the implementation part of the Master's thesis *Diseño,
caracterización e integración de un coprocesador de suma FP8 en un SoC RISC-V
basado en hardware abierto* (Pablo Jiménez Carretero, Máster en Sistemas
Microelectrónicos Basados en Arquitecturas Abiertas, Universidad de
Castilla-La Mancha, 2026). The thesis document is licensed under
[CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/).

The master's programme was funded by the Spanish Ministry for Digital
Transformation and Civil Service through the PERTE Chip programme (UCLM Chair,
TSI-069100-2023-0014).

---

# Operadores de suma FP8 en hardware

[🇬🇧 English](#fp8-hardware-adders) · 🇪🇸 Español

Sumadores FP8 (E4M3 y E5M2) en SystemVerilog, cada uno en versión
combinacional y con una etapa de pipeline. Se diseñaron, se verificaron frente a
un modelo de referencia en Python, se caracterizaron con un flujo de código
abierto sobre SkyWater 130 nm y se integraron como coprocesador en el SoC RISC-V
X-HEEP. Es la parte práctica de un Trabajo de Fin de Máster (ver
[TFM y cita](#tfm-y-cita)).

## Puntos destacados

- Cuatro operadores RTL: `E4M3` y `E5M2`, combinacionales y `_seg` (segmentados).
- Sumadores/restadores Kogge–Stone de anchura reducida escritos de forma
  explícita, en lugar de dejar que la herramienta de síntesis elija cómo mapear
  `+` y `-`.
- Reglas completas de NaN, infinitos (E5M2), subnormales, bit *sticky* y
  redondeo al más cercano con empate a par (RNE); saturación al máximo finito
  en E4M3.
- Verificación bit a bit contra un modelo de referencia en Python, con 100 % de
  cobertura de líneas en los módulos diseñados.
- Flujo de código abierto de principio a fin: Verilator, Yosys, OpenSTA,
  SkyWater 130 nm.
- Integración como coprocesador de instrucciones personalizadas en X-HEEP
  mediante la CORE-V eXtension Interface (CV-X-IF).

## Alcance del diseño

Los operadores reciben dos operandos FP8 de 8 bits y producen su suma:

| Formato | Codificación | Tratamiento específico |
| --- | --- | --- |
| E4M3 | 1 bit de signo, 4 de exponente y 3 de fracción | Reconoce NaN y satura el desbordamiento al máximo finito representable. |
| E5M2 | 1 bit de signo, 5 de exponente y 2 de fracción | Reconoce NaN e infinitos; el desbordamiento produce infinito. |

Cada formato cuenta con dos implementaciones:

| Módulo | Organización |
| --- | --- |
| [`fp8_e4m3_adder`](hw/rtl/fp8_e4m3_adder.sv) | E4M3 combinacional |
| [`fp8_e4m3_adder_seg`](hw/rtl/fp8_e4m3_adder_seg.sv) | E4M3 con registro de pipeline |
| [`fp8_e5m2_adder`](hw/rtl/fp8_e5m2_adder.sv) | E5M2 combinacional |
| [`fp8_e5m2_adder_seg`](hw/rtl/fp8_e5m2_adder_seg.sv) | E5M2 con registro de pipeline |

Interfaz: `a_i[7:0]`, `b_i[7:0]`, `sum_o[7:0]` y `rst_ni` activo a nivel bajo.
Las versiones `_seg` añaden `clk_i`.

## Datapath

Las implementaciones realizan, en términos generales, estas operaciones:

1. Separan signo, exponente y fracción, e identifican ceros y valores
   especiales.
2. Comparan los exponentes y alinean las significaciones. El bit implícito se
   incorpora a los valores normales y los bits descartados se resumen mediante
   un bit *sticky*.
3. Suman o restan las significaciones según los signos. Se reutilizan
   sumadores/restadores Kogge–Stone de anchura reducida.
4. Normalizan el resultado mediante un detector de primer uno, y redondean
   antes de volver a empaquetar el resultado FP8.
5. Aplican las reglas propias de cada formato para NaN, infinito,
   subnormales y desbordamiento.

Decisiones de diseño:

- **Primero el operando mayor.** Se selecciona el operando de mayor magnitud para
  que la resta efectiva nunca produzca un resultado en complemento a dos.
- **Redondeo.** Los bits de guarda, redondeo y *sticky* controlan el RNE con
  `round_up = G & (S | R | LSB)`. El acarreo del redondeo incrementa el
  exponente.
- **Elección del sumador.** Se compararon ripple-carry, Brent–Kung y
  Kogge–Stone por profundidad lógica, área y fan-out; se eligió Kogge–Stone por
  su profundidad `O(log₂ N)`. Con operandos de 8 bits, la red de prefijo tiene
  3 niveles con fan-out 2.
- **Datapaths específicos por formato.** El restador de exponentes y el detector
  de primer uno se especializan para cada formato porque cambian los anchos de
  exponente y significación (la resta de exponentes de E4M3 necesita dos
  niveles; la de E5M2, tres).

La versión sin sufijo `_seg` es combinacional y no tiene entrada de reloj. La
versión `_seg` registra los operandos e intermediarios después de la operación
de significación; la normalización, el redondeo y la selección de casos
especiales quedan en lógica combinacional posterior a ese registro. Es una
frontera de pipeline (un ciclo de latencia), no una interfaz con señales
`valid/ready`.

El punto de corte se eligió tras analizar la profundidad lógica: el retardo lo
dominan el *barrel shifter* de alineación y la lógica de normalización junto con
el redondeo RNE. Registrar justo después de la suma/resta de significaciones
reparte la carga entre los dos ciclos. Cortar antes del sumador o después de la
normalización dejaría una etapa claramente más cargada que la otra.

Los módulos auxiliares están en [`hw/rtl/`](hw/rtl/). Los bancos de prueba se
encuentran en [`hw/tb/`](hw/tb/), y los scripts e informes de síntesis/temporización
en [`yosys/`](yosys/).

## Verificación

- **Modelo de referencia.** El paquete Python [`fplib/`](fplib/) se extendió con
  clases FP8 E4M3 y E5M2 (empaquetado/desempaquetado, NaN, infinitos,
  subnormales, saturación). Genera los vectores de prueba y los resultados
  esperados.
- **Pruebas dirigidas** de detección y propagación de NaN, manejo de `±∞`
  (`∞ − ∞ → NaN`), operandos subnormales, alineación con bit *sticky*, empates
  de RNE y desbordamiento/saturación, comprobadas en trazas de GTKWave.
- **Pruebas aleatorias.** Se exportan 1.024 pares de operandos aleatorios y sus
  sumas esperadas como archivos `.hex`, se cargan con `$readmemh` y se comparan
  bit a bit. La ejecución documentada (E5M2 combinacional) terminó sin
  discrepancias.
- **Cobertura.** Verilator se compila con `--coverage-line` y
  `--coverage-toggle`, limitado a la jerarquía del DUT. El informe muestra 100 %
  de cobertura de líneas en las cuatro variantes de sumador.
- **Variantes segmentadas:** se comprobó que se comportan igual que las
  combinacionales con exactamente un ciclo más de latencia.

## Resultados de síntesis

Flujo: Yosys (`read_slang`, `synth`, `flatten`, `dfflibmap`, `abc -dff -D 1`)
mapeado a la biblioteca Liberty `sky130_fd_sc_hd` en esquina típica (tt, 25 °C,
1,8 V), seguido de análisis de tiempos estático con OpenSTA. Los resultados son
estimaciones posteriores a la síntesis; no se hizo place and route.

| Versión | Celdas | Área (µm²) | Niveles lógicos | Retardo (ns) | fMAX (MHz) |
| --- | ---: | ---: | ---: | ---: | ---: |
| E4M3 combinacional | 276 | 1809,24 | 24 | 6,978 | 143,37 |
| E4M3 segmentado (`_seg`) | 308 | 2611,25 | 15 | 4,972 | 201,12 |
| E5M2 combinacional | 258 | 1595,28 | 27 | 8,130 | 123,00 |
| E5M2 segmentado (`_seg`) | 335 | 2722,61 | 16 | 4,417 | 226,40 |

Qué muestran las cifras:

- La segmentación sube la fMAX unas 1,4 veces (E4M3) y 1,8 veces (E5M2), y
  cuesta aproximadamente +44 % y +71 % de área, en parte por los registros
  añadidos y en parte porque la herramienta ya no puede optimizar a través de la
  frontera del pipeline.
- Sin segmentar, E5M2 es más lento que E4M3 (camino de exponente más ancho);
  segmentado, el orden se invierte.
- E5M2 ocupa más área en la versión segmentada por el tratamiento adicional de
  NaN/infinitos y por los indicadores registrados extra.
- Los informes completos están en [`yosys/`](yosys/). El TFM compara estas cifras
  con sumadores publicados en 45 nm; como los nodos son distintos, esa
  comparación solo es orientativa.

## Integración en SoC (X-HEEP, CV-X-IF)

Como prueba de concepto, se integraron los sumadores **combinacionales** en
X-HEEP (mediante el fork GR-HEEP) como coprocesador `xif_copro` conectado a un
núcleo `cv32e40px`:

- Dos instrucciones personalizadas de tipo R en el espacio `custom-0` (`0x2B`),
  una por formato, gestionadas ampliando el paquete, el predecodificador y la
  etapa de ejecución del coprocesador.
- Los operandos se toman del byte menos significativo de cada registro fuente y
  el resultado se extiende con ceros a 32 bits. Con los sumadores combinacionales
  el resultado está disponible en el mismo ciclo (0 ciclos de parada extra).
- El software las invoca con ensamblador en línea de C (`.insn r`).
- Una prueba end-to-end en C ejecuta las instrucciones en el SoC simulado y
  compara los valores devueltos con la referencia de `fplib`.

Las variantes segmentadas no se integraron en el SoC. Los archivos de integración
y el firmware se describen en el TFM (capítulos 3.5 y 4.1.5).
Consulta el [repositorio de integración con X-HEEP](https://github.com/pablojc105/GR-HEEP-FP8-Acc/tree/fp8-xif-integration).

## Dependencias de aplicaciones y herramientas

| Herramienta | Uso | Necesaria para |
| --- | --- | --- |
| Python 3.8 o superior | Ejecutar el paquete Python y sus pruebas. Los metadatos del paquete declaran NumPy y SciPy como dependencias. | Biblioteca Python |
| Verilator | Compilar y ejecutar los bancos de prueba SystemVerilog, con trazado VCD e instrumentación de cobertura. | Simulación RTL |
| GNU Make y una herramienta de compilación C++ | Ejecutar los Makefiles de simulación y compilar el simulador generado por Verilator. | Simulación RTL |
| Yosys con el frontend `read_slang` | Ejecutar los scripts de síntesis. Usan la biblioteca Liberty SkyWater de 130 nm incluida en `yosys/technology/sky130_fd_sc_hd__tt_025C_1v80.lib`. | Síntesis |
| GTKWave | Abrir las trazas VCD generadas por las simulaciones; es un visor, no una dependencia de simulación. | Inspección opcional de ondas |
| `verilator_coverage` y `genhtml` | Generar informes HTML de cobertura mediante el objetivo `coverage` de los Makefiles de simulación. | Informes de cobertura opcionales |
| pytest | Ejecutar las pruebas Python; está incluido en el grupo de dependencias opcionales `dev`. | Pruebas Python opcionales |

## Ejecutar las simulaciones

Desde la raíz del repositorio, el Makefile principal delega en los cuatro
Makefiles de simulación:

```sh
make sim-e4m3
make sim-e4m3-seg
make sim-e5m2
make sim-e5m2-seg
```

Usa `make sim` para ejecutar los cuatro, `make compile` para compilarlos sin
ejecutarlos, `make coverage` para generar sus informes de cobertura o
`make clean` para borrar los artefactos de compilación de simulación.

## Integración continua

GitHub Actions ejecuta `pytest`, el lint de Verilator, las simulaciones RTL y
una comprobación que exige el 100 % de cobertura de líneas. No cubre síntesis,
bitstreams FPGA ni flujos ASIC.

Ejecuta localmente las mismas comprobaciones con:

```sh
python -m pip install -e ".[dev]"
pytest
make sim-e4m3
make sim-e4m3-seg
make sim-e5m2
make sim-e5m2-seg
make coverage
```

## Biblioteca Python y atribución

El paquete [`fplib/`](fplib/) conserva la biblioteca Python FP8 que sirve de
base software a este repositorio. Se basa en `fplib` de Skyworks Solutions; los
modelos de referencia FP8 E4M3/E5M2 usados aquí se añadieron como extensión para
el TFM. Se mantienen sus avisos de atribución y la licencia MIT incluidos en
[`LICENSE`](LICENSE) (copyright de FloatingPoint Contributors, 2025). La
aportación descrita aquí se centra en los operadores RTL y en sus variantes de
hardware; el código Python heredado no se presenta como una implementación nueva
de hardware.

## Estado y límites

- Alcance: suma FP8 en E4M3 y E5M2. No hay multiplicadores, divisores, unidades
  FMA/MAC ni una FPU genérica.
- Las cifras de síntesis y temporización dependen de la biblioteca de celdas, la
  esquina y las restricciones usadas, y son estimaciones posteriores a la
  síntesis, sin place and route, parásitos ni análisis de potencia. No son
  mediciones de un chip fabricado.
- La verificación es dirigida más aleatoria (1.024 vectores) con 100 % de
  cobertura de **líneas**. El espacio de entradas completo (2¹⁶ pares de
  operandos por formato) no se recorre de forma exhaustiva en los resultados
  documentados, y no hay verificación formal ni entorno UVM (Verilator no
  soporta UVM).
- Solo se integraron en X-HEEP los sumadores combinacionales, como prueba de
  concepto que usa el byte bajo de los registros de 32 bits.

**Posibles siguientes pasos:** multiplicadores/FMA/MAC en FP8, empaquetado SIMD
de subpalabras (cuatro operaciones FP8 por registro de 32 bits), otros PDK (IHP
SG13G2, GF180MCU) y soporte en LLVM/GCC para sustituir el ensamblador en línea.

## TFM y cita

Este repositorio es la parte de implementación del Trabajo de Fin de Máster
*Diseño, caracterización e integración de un coprocesador de suma FP8 en un SoC
RISC-V basado en hardware abierto* (Pablo Jiménez Carretero, Máster en Sistemas
Microelectrónicos Basados en Arquitecturas Abiertas, Universidad de
Castilla-La Mancha, 2026). El documento del TFM se distribuye bajo
[CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/).

El máster fue financiado por el Ministerio para la Transformación Digital y de
la Función Pública mediante el programa PERTE Chip (Cátedra UCLM,
TSI-069100-2023-0014).
