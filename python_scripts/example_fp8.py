"""Concrete FP8 examples for the FloatingPoint library matching SystemVerilog Testbenches."""

import os
import sys

# Add the parent directory to path for development
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

import fplib


def run_test(name, format_cls, stack_a, stack_b, expected_results):
    print(f"\n{'='*10} EJECUTANDO TESTBENCH {name} {'='*10}")
    engine = fplib.ArithmeticEngine()
    
    for i, (hex_a, hex_b, hex_exp) in enumerate(zip(stack_a, stack_b, expected_results)):
        # Enfoque A: Instanciar usando el método de bits brutos (.from_bits)
        # Si tu librería usa otra nomenclatura como .from_integer() o similar, cámbialo aquí.
        try:
            a = format_cls.from_bits(hex_a)
            b = format_cls.from_bits(hex_b)
            exp_res = format_cls.from_bits(hex_exp)
        except AttributeError:
            # Enfoque B (Fallback): Si la librería acepta el entero directamente en el constructor
            # pasándole un flag o si detecta que es un entero.
            a = format_cls(hex_a)
            b = format_cls(hex_b)
            expected_results = format_cls(expected_results)
        
        res = engine.add(a, b)
        
        # Eliminamos espacios en la cadena binaria del resultado y convertimos a hex
        binary_clean = res.binary.replace(" ", "")
        res_hex = int(binary_clean, 2)
        
        status = "OK" if res_hex == hex_exp or (res.is_nan() and exp_res.is_nan()) else "ERROR"
        
        print(f"[{status}] Caso {i}: {hex_a:02x} + {hex_b:02x} -> "
              f"Resultado: {res_hex:02x} (Esperado: {hex_exp:02x}) | "
              f"Valores reales: {a.to_float()} + {b.to_float()} = {res.to_float()}")


def main():
    print("FloatingPoint Library - FP8 Verification Script")
    print("=" * 50)

    # --- DATOS DEL TESTBENCH E4M3 ---
    e4m3_a   = [0x3c, 0x3c, 0xbc, 0x73, 0x02, 0x7b, 0x7f, 0x00]
    e4m3_b   = [0x3c, 0xbc, 0xbc, 0x73, 0x01, 0x40, 0x3c, 0x00]
    e4m3_exp = [0x44, 0x00, 0xc4, 0x78, 0x03, 0x7f, 0x7f, 0x00]

    # Ejecutar verificación E4M3
    run_test("FP8 E4M3", fplib.FP8E4M3, e4m3_a, e4m3_b, e4m3_exp)

    # --- DATOS DEL TESTBENCH E5M2 ---
    e5m2_a   = [0x3C, 0x3C, 0xBC, 0x3C, 0x01, 0x7B, 0x7C, 0x7D]
    e5m2_b   = [0x3E, 0xBC, 0xBC, 0x01, 0x01, 0x7B, 0x3C, 0x3C]
    e5m2_exp = [0x41, 0x00, 0xC0, 0x3C, 0x02, 0x7C, 0x7C, 0x7F] # Incluye tu corrección del Caso 1 (41)

    # Ejecutar verificación E5M2
    run_test("FP8 E5M2", fplib.FP8E5M2, e5m2_a, e5m2_b, e5m2_exp)


if __name__ == "__main__":
    main()