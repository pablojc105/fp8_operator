"""Script para generar vectores de prueba FP8 (E4M3 y E5M2) para SystemVerilog Testbenches."""

import os
import random
import sys

# Añadir el directorio padre al path para fplib
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

import fplib


def get_fp_result(format_cls, engine, hex_a, hex_b):
    """Calcula el resultado en hex a partir de bits usando fplib."""
    a = format_cls(hex_a)
    b = format_cls(hex_b)

    # 1. Si alguno es NaN
    if a.is_nan() or b.is_nan():
        res = format_cls.from_float(float("nan"))
    else:
        # 2. Convertimos a float, sumamos en Python y reconvertimos a FP8
        val_a = a.to_float()
        val_b = b.to_float()
        res_float = val_a + val_b
        res = format_cls.from_float(res_float)

    return res.raw_bits

def generate_hex_file(
    filename, format_cls, num_samples=256, start_address=0x0
):
    """Genera un archivo .hex intercalando [opa, opb, res] por cada caso de prueba."""
    engine = fplib.ArithmeticEngine()
    random.seed(42)  # Semilla fija para reproducibilidad

    # Cada caso genera 3 bytes: Operand A, Operand B, Result
    raw_bytes = []
    for i in range(num_samples):
        hex_a = random.randint(0x00, 0xFF)
        hex_b = random.randint(0x00, 0xFF)
        hex_res = get_fp_result(format_cls, engine, hex_a, hex_b)
        print(f"[{i:03}] A={hex_a:02X}  B={hex_b:02X}  RES={hex_res:02X} ")
        raw_bytes.extend([hex_a, hex_b, hex_res])

    # Escritura en formato de memoria de SystemVerilog ($readmemh)
    with open(filename, "w") as f:
        f.write(f"@{start_address:08X}\n")

        # Agrupamos los bytes de 16 en 16 por línea
        bytes_per_line = 16
        for i in range(0, len(raw_bytes), bytes_per_line):
            chunk = raw_bytes[i : i + bytes_per_line]
            line_str = " ".join(f"{b:02X}" for b in chunk)
            f.write(f"{line_str}\n")

    print(
        f"[OK] Archivo '{filename}' generado con éxito ({num_samples} vectores = {len(raw_bytes)} bytes)."
    )


def main():
    print("Generador de Vectores de Prueba FP8 para SystemVerilog")
    print("=" * 60)

    # Generar vectores para FP8 E4M3
    generate_hex_file("sim/test_arrays/tb_vectors_e4m3.hex", fplib.FP8E4M3, num_samples=1024)

    # Generar vectores para FP8 E5M2
    generate_hex_file("sim/test_arrays/tb_vectors_e5m2.hex", fplib.FP8E5M2, num_samples=1024)


if __name__ == "__main__":
    main()