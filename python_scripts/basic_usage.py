"""
Basic usage examples for the FloatingPoint library
"""

import sys
import os

# Add the parent directory to path for development
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

import fplib

def main():
    """Demonstrate basic fplib functionality"""
    print("FloatingPoint Library Examples")
    print("=" * 40)
    
    # Create floating-point values
    print("\n1. Creating floating-point values:")
    a = fplib.FP32(3.14159)
    b = fplib.BF16(2.71828)
    c = fplib.FP16(1.41421)
    
    print(f"FP32(3.14159): {a.binary}")
    print(f"BF16(2.71828): {b.binary}")  
    print(f"FP16(1.41421): {c.binary}")
    
    # Show components
    print("\n2. Bit field components:")
    print(f"FP32 components: {a.components}")
    print(f"BF16 components: {b.components}")
    print(f"FP16 components: {c.components}")
    
    # Convert back to float
    print("\n3. Convert back to Python float:")
    print(f"FP32 -> float: {a.to_float()}")
    print(f"BF16 -> float: {b.to_float()}")
    print(f"FP16 -> float: {c.to_float()}")
    
    # Special values
    print("\n4. Special values:")
    zero = fplib.FP32(0.0)
    inf = fplib.FP32(float('inf'))
    nan = fplib.FP32(float('nan'))
    
    print(f"Zero: {zero.binary} (is_zero: {zero.is_zero()})")
    print(f"Inf:  {inf.binary} (is_infinity: {inf.is_infinity()})")
    print(f"NaN:  {nan.binary} (is_nan: {nan.is_nan()})")
    
    # Arithmetic (basic placeholder)
    print("\n5. Basic arithmetic:")
    engine = fplib.ArithmeticEngine()
    result = engine.add(a, fplib.FP32(1.0))
    print(f"3.14159 + 1.0 = {result.to_float()}")
    
    # Format conversion
    print("\n6. Format conversion:")
    bf16_from_fp32 = fplib.BF16(a.to_float())
    fp32_from_bf16 = bf16_from_fp32.to_fp32()
    print(f"FP32 -> BF16 -> FP32: {a.to_float()} -> {bf16_from_fp32.to_float()} -> {fp32_from_bf16.to_float()}")
    
    print("\nBasic functionality working! 🎉")
    print("Full implementation with proper arithmetic, rounding, and PyTorch integration coming next.")

if __name__ == "__main__":
    main()