"""Generate exhaustive FP8 addition vectors for SystemVerilog testbenches."""

import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

import fplib


def get_fp_result(format_cls, hex_a, hex_b):
    """Calculate the expected result for a pair of raw FP8 values."""
    a = format_cls(hex_a)
    b = format_cls(hex_b)

    if a.is_nan() or b.is_nan():
        result = format_cls.from_float(float("nan"))
    else:
        result = format_cls.from_float(a.to_float() + b.to_float())

    return result.raw_bits


def generate_hex_file(filename, format_cls, start_address=0x0):
    """Write all 2^16 operand pairs and their results in $readmemh format."""
    raw_bytes = []
    for hex_a in range(0x100):
        for hex_b in range(0x100):
            raw_bytes.extend(
                [hex_a, hex_b, get_fp_result(format_cls, hex_a, hex_b)]
            )

    os.makedirs(os.path.dirname(filename), exist_ok=True)
    with open(filename, "w", encoding="ascii") as output:
        output.write(f"@{start_address:08X}\n")
        for i in range(0, len(raw_bytes), 16):
            chunk = raw_bytes[i : i + 16]
            output.write(" ".join(f"{byte:02X}" for byte in chunk) + "\n")

    print(
        f"[OK] Generated '{filename}' "
        f"(65536 vectors = {len(raw_bytes)} bytes)."
    )


def main():
    repo_root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    output_dir = os.path.join(repo_root, "sim", "test_arrays")

    generate_hex_file(
        os.path.join(output_dir, "full_test_vectors_e4m3.hex"),
        fplib.FP8E4M3,
    )
    generate_hex_file(
        os.path.join(output_dir, "full_test_vectors_e5m2.hex"),
        fplib.FP8E5M2,
    )


if __name__ == "__main__":
    main()
