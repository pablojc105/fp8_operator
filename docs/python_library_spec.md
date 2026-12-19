# Python Floating-Point Library Specification

## Overview

This document specifies a comprehensive Python library for floating-point arithmetic operations, format analysis, and hardware simulation. The library provides precise control over floating-point behavior including rounding modes, flush-to-zero (FTZ) handling, and comparison with PyTorch operations.

## 🚀 Current Implementation Status (Updated September 2025)

**✅ WORKING NOW:**
- **Package Structure**: Pip-installable with `pip install -e .`
- **Core Formats**: FP32, FP16, BF16 classes with binary representation
- **Bit Analysis**: `binary` property, `components` extraction, special value detection
- **Basic Arithmetic**: Placeholder ArithmeticEngine (uses Python float internally)
- **Format Conversion**: BF16 ↔ FP32 conversion working
- **Examples**: `examples/basic_usage.py` demonstrates all working features

**🔄 IN PROGRESS:**
- **Web Interface**: Basic entry points created, full FastAPI implementation planned
- **Command Line Tools**: Basic structure, full functionality planned

**📋 PLANNED:**
- **Full Arithmetic**: IEEE-compliant addition/multiplication with all rounding modes
- **FP8 Support**: E4M3 and E5M2 formats for AI applications
- **PyTorch Integration**: Comparison and validation tools
- **Hardware Simulation**: FPU behavior modeling with FTZ support

## Core Design Principles

1. **Format Agnostic**: Support for IEEE-754 (FP32, FP16, FP64) and custom formats (BF16, FP8 variants)
2. **Bit-Level Control**: Direct manipulation and inspection of binary representations
3. **Hardware Accuracy**: Simulate actual hardware behavior including edge cases
4. **PyTorch Integration**: Compare results with PyTorch operations for validation
5. **Educational Focus**: Clear, inspectable implementations for learning
6. **Performance Options**: Fast paths for common operations, detailed paths for analysis

## Library Structure (Updated - Actual Implementation)

```text
fplib/                          # Main package (pip installable)
├── __init__.py                 # Core library - ALL functionality in one file ✅ IMPLEMENTED
├── pytorch_bridge.py           # PyTorch integration (separate module) 🔄 PLANNED
├── web/                        # Web interface modules
│   ├── main.py                 # Web app entry point ✅ BASIC
│   ├── templates/              # HTML templates 🔄 PLANNED
│   └── static/                 # CSS, JS, assets 🔄 PLANNED
└── cli/                        # Command-line tools
    ├── convert.py              # Format converter ✅ BASIC
    └── analyze.py              # Analysis tool ✅ BASIC

# Supporting structure:
examples/                       # Usage examples
├── basic_usage.py              # Working demo ✅ IMPLEMENTED
docs/                           # Documentation
├── python_library_spec.md     # This file ✅ CURRENT
tests/                          # Test suite 🔄 PLANNED
setup.py & pyproject.toml       # Package configuration ✅ IMPLEMENTED
```

**Key Design Decision**: Single main file (`fplib/__init__.py`) contains all core functionality for:
- Simpler development and maintenance
- Easier imports: `from fplib import FP32, BF16, ArithmeticEngine`
- No circular import issues
- Better for educational use (all code in one place)

## Core Classes

### 1. FloatingPointBase (Abstract Base Class)

```python
class FloatingPointBase(ABC):
    """Abstract base for all floating-point number representations"""
    
    # Class attributes (overridden by subclasses)
    SIGN_BITS: int
    EXPONENT_BITS: int  
    MANTISSA_BITS: int
    BIAS: int
    
    # Core properties
    @property
    def sign_bit(self) -> int
    @property  
    def exponent_bits(self) -> int
    @property
    def mantissa_bits(self) -> int
    @property
    def raw_bits(self) -> int
    
    # Abstract methods (must be implemented)
    @abstractmethod
    def to_float(self) -> float
    @abstractmethod
    def from_float(cls, value: float, rounding: RoundingMode) -> 'FloatingPointBase'
```

### 2. IEEE754 Format Classes ✅ **IMPLEMENTED**

```python
class FP32(FloatingPointBase):
    """IEEE-754 single precision (32-bit) floating-point"""
    SIGN_BITS = 1
    EXPONENT_BITS = 8
    MANTISSA_BITS = 23
    BIAS = 127
    
    def __init__(self, value: Union[float, int] = 0.0):
        # ✅ WORKING: Converts Python float to FP32 bits using struct
    
    @classmethod
    def from_bits(cls, bits: int) -> 'FP32':
        # ✅ WORKING: Create from raw bit pattern

class FP16(FloatingPointBase):
    """IEEE-754 half precision (16-bit) floating-point"""
    SIGN_BITS = 1
    EXPONENT_BITS = 5
    MANTISSA_BITS = 10
    BIAS = 15
    
    # ✅ WORKING: Basic FP32->FP16 conversion (needs refinement for full IEEE compliance)

class FP64(FloatingPointBase):
    """IEEE-754 double precision (64-bit) floating-point"""
    SIGN_BITS = 1
    EXPONENT_BITS = 11
    MANTISSA_BITS = 52
    BIAS = 1023
    
    # 🔄 PLANNED: Not yet implemented
```

### 3. Custom Format Classes ✅ **BF16 IMPLEMENTED**, 🔄 **FP8 PLANNED**

```python
class BF16(FloatingPointBase):
    """Google's bfloat16 format (16-bit)"""
    SIGN_BITS = 1
    EXPONENT_BITS = 8
    MANTISSA_BITS = 7
    BIAS = 127
    
    def __init__(self, value: Union[float, int] = 0.0):
        # ✅ WORKING: Simple FP32 truncation to BF16
    
    def to_fp32(self) -> FP32:
        # ✅ WORKING: Zero-pad mantissa to convert back

class FP8_E4M3(FloatingPointBase):
    """FP8 with 4 exponent bits, 3 mantissa bits"""
    SIGN_BITS = 1
    EXPONENT_BITS = 4
    MANTISSA_BITS = 3
    BIAS = 7
    
    # 🔄 PLANNED: Implementation needed for AI/ML applications

class FP8_E5M2(FloatingPointBase):
    """FP8 with 5 exponent bits, 2 mantissa bits"""
    SIGN_BITS = 1
    EXPONENT_BITS = 5
    MANTISSA_BITS = 2
    BIAS = 15
    
    # 🔄 PLANNED: Implementation needed for AI/ML applications
```

## Key Features and Methods

### 1. Binary Representation and Analysis ✅ **CORE FEATURES IMPLEMENTED**

```python
# ✅ WORKING: Current implementation provides:

@property
def binary(self) -> str:
    """Return binary string: '0 01111111 10010010000111111011011'"""
    # ✅ IMPLEMENTED: Formats with spaces between fields

@property  
def components(self) -> Dict[str, int]:
    """Return sign, exponent, mantissa as integers"""
    # ✅ IMPLEMENTED: Returns {'sign': 0, 'exponent': 127, 'mantissa': 4788176}

@property
def sign_bit(self) -> int:
    """Extract sign bit"""
    # ✅ IMPLEMENTED

@property
def exponent_bits_value(self) -> int:
    """Extract exponent field"""
    # ✅ IMPLEMENTED

@property
def mantissa_bits_value(self) -> int:
    """Extract mantissa field"""  
    # ✅ IMPLEMENTED

# Special value detection - ✅ IMPLEMENTED:
def is_zero(self) -> bool:
def is_infinity(self) -> bool: 
def is_nan(self) -> bool:
def is_subnormal(self) -> bool:

# 🔄 PLANNED ENHANCEMENTS:
def get_bit_layout(self) -> Dict[str, Any]:
    """Detailed bit field breakdown with positions"""
    
def from_binary_string(cls, binary_str: str) -> 'FloatingPointBase':
    """Create from binary string"""
    
def get_decoded_values(self) -> Dict[str, Any]:
    """Human-readable analysis with bias-adjusted values"""
```

### 2. Arithmetic Operations

```python
class ArithmeticEngine:
    """Configurable arithmetic engine with rounding and FTZ support"""
    
    def __init__(self, 
                 rounding_mode: RoundingMode = RoundingMode.NEAREST_EVEN,
                 flush_to_zero: bool = False,
                 denormals_are_zero: bool = False):
        self.rounding_mode = rounding_mode
        self.flush_to_zero = flush_to_zero
        self.denormals_are_zero = denormals_are_zero
    
    def add(self, a: FloatingPointBase, b: FloatingPointBase) -> FloatingPointBase:
        """Floating-point addition with configurable behavior"""
        
    def multiply(self, a: FloatingPointBase, b: FloatingPointBase) -> FloatingPointBase:
        """Floating-point multiplication with configurable behavior"""
        
    def fused_multiply_add(self, a: FloatingPointBase, b: FloatingPointBase, 
                          c: FloatingPointBase) -> FloatingPointBase:
        """Fused multiply-add: (a * b) + c with single rounding"""
        
    def divide(self, a: FloatingPointBase, b: FloatingPointBase) -> FloatingPointBase:
        """Floating-point division with configurable behavior"""
```

### 3. Rounding Modes

```python
class RoundingMode(Enum):
    """IEEE-754 rounding modes"""
    NEAREST_EVEN = "nearest_even"           # Round to nearest, ties to even (default)
    NEAREST_AWAY = "nearest_away"           # Round to nearest, ties away from zero
    TOWARD_ZERO = "toward_zero"             # Truncate (round toward zero)
    TOWARD_POSITIVE = "toward_positive"     # Round toward +∞
    TOWARD_NEGATIVE = "toward_negative"     # Round toward -∞
    STOCHASTIC = "stochastic"               # Stochastic rounding (for ML)

class RoundingEngine:
    """Implements various rounding algorithms"""
    
    @staticmethod
    def round_to_nearest_even(mantissa: int, guard: bool, round_bit: bool, 
                             sticky: bool) -> Tuple[int, bool]:
        """Implement round-to-nearest-even (banker's rounding)"""
        
    @staticmethod
    def round_stochastic(mantissa: int, guard: bool, round_bit: bool, 
                        sticky: bool, random_state: np.random.RandomState) -> Tuple[int, bool]:
        """Implement stochastic rounding for ML applications"""
```

### 4. Special Value Handling

```python
def is_zero(self) -> bool:
    """Check if value represents zero (±0)"""
    
def is_infinity(self) -> bool:
    """Check if value represents infinity (±∞)"""
    
def is_nan(self) -> bool:
    """Check if value is Not a Number"""
    
def is_subnormal(self) -> bool:
    """Check if value is subnormal/denormal"""
    
def is_normal(self) -> bool:
    """Check if value is in normal range"""

class SpecialValues:
    """Factory for creating special values"""
    
    @classmethod
    def positive_zero(cls, format_class: Type[FloatingPointBase]) -> FloatingPointBase:
    
    @classmethod  
    def negative_zero(cls, format_class: Type[FloatingPointBase]) -> FloatingPointBase:
    
    @classmethod
    def positive_infinity(cls, format_class: Type[FloatingPointBase]) -> FloatingPointBase:
    
    @classmethod
    def negative_infinity(cls, format_class: Type[FloatingPointBase]) -> FloatingPointBase:
    
    @classmethod
    def quiet_nan(cls, format_class: Type[FloatingPointBase], payload: int = 0) -> FloatingPointBase:
    
    @classmethod
    def signaling_nan(cls, format_class: Type[FloatingPointBase], payload: int = 0) -> FloatingPointBase:
```

### 5. Format Conversions

```python
class FormatConverter:
    """Convert between different floating-point formats"""
    
    @staticmethod
    def convert(value: FloatingPointBase, target_format: Type[FloatingPointBase],
                rounding: RoundingMode = RoundingMode.NEAREST_EVEN) -> FloatingPointBase:
        """Convert between any two formats"""
    
    @staticmethod
    def fp32_to_fp16(value: FP32, rounding: RoundingMode = RoundingMode.NEAREST_EVEN) -> FP16:
        """Optimized FP32 to FP16 conversion"""
    
    @staticmethod
    def fp32_to_bf16(value: FP32) -> BF16:
        """FP32 to BF16 conversion (simple truncation)"""
    
    @staticmethod
    def any_to_fp8(value: FloatingPointBase, e4m3: bool = True, 
                   scaling_factor: float = 1.0) -> Union[FP8_E4M3, FP8_E5M2]:
        """Convert to FP8 with optional scaling"""
```

### 6. PyTorch Integration

```python
class PyTorchBridge:
    """Integration layer for PyTorch comparison and validation"""
    
    def __init__(self, device: str = 'cpu'):
        self.device = device
        
    def compare_operation(self, operation: str, *args, 
                         pytorch_dtype: torch.dtype = torch.float32) -> Dict[str, Any]:
        """Compare library operation with PyTorch equivalent"""
        
    def validate_conversion(self, values: List[float], 
                          source_format: Type[FloatingPointBase],
                          target_format: Type[FloatingPointBase]) -> Dict[str, Any]:
        """Validate format conversions against PyTorch"""
        
    def benchmark_accuracy(self, operation: str, num_samples: int = 10000) -> Dict[str, Any]:
        """Benchmark accuracy differences between library and PyTorch"""
        
    def export_to_pytorch(self, values: List[FloatingPointBase], 
                         dtype: torch.dtype) -> torch.Tensor:
        """Convert library values to PyTorch tensor"""
        
    def import_from_pytorch(self, tensor: torch.Tensor, 
                           format_class: Type[FloatingPointBase]) -> List[FloatingPointBase]:
        """Import PyTorch tensor values to library format"""
```

### 7. Hardware Simulation Features

```python
class HardwareBehavior:
    """Simulate actual hardware floating-point unit behavior"""
    
    def __init__(self, 
                 pipeline_stages: int = 1,
                 supports_denormals: bool = True,
                 flush_to_zero: bool = False,
                 exception_flags: bool = True):
        self.pipeline_stages = pipeline_stages
        self.supports_denormals = supports_denormals
        self.flush_to_zero = flush_to_zero
        self.exception_flags = exception_flags
        
    def simulate_add(self, a: FloatingPointBase, b: FloatingPointBase) -> Dict[str, Any]:
        """Simulate hardware adder behavior with timing and flags"""
        return {
            'result': result,
            'cycles': self.pipeline_stages,
            'exceptions': {'overflow': False, 'underflow': False, 'inexact': True},
            'intermediate_steps': [...]  # For educational purposes
        }
        
    def get_hardware_cost_estimate(self, format_class: Type[FloatingPointBase]) -> Dict[str, Any]:
        """Estimate relative hardware cost for different formats"""
        return {
            'multiplier_area_relative': 1.0,  # Relative to FP32
            'adder_area_relative': 1.0,
            'power_relative': 1.0,
            'frequency_impact': 1.0
        }
```

## 💡 Current Working API Examples

### ✅ What You Can Use Right Now

```python
import fplib

# Create floating-point values
a = fplib.FP32(3.14159)
b = fplib.BF16(2.71828) 
c = fplib.FP16(1.41421)

# Inspect binary representation (✅ WORKING)
print(a.binary)       # "0 10000000 10010010000111111010000"
print(a.components)   # {'sign': 0, 'exponent': 128, 'mantissa': 4788176}

# Special value detection (✅ WORKING)
zero = fplib.FP32(0.0)
inf = fplib.FP32(float('inf'))
print(f"Zero: {zero.is_zero()}")      # True
print(f"Inf: {inf.is_infinity()}")    # True

# Format conversion (✅ WORKING)
bf16_val = fplib.BF16(3.14159)
fp32_back = bf16_val.to_fp32()
print(f"FP32->BF16->FP32: {fp32_back.to_float()}")  # Shows precision loss

# Basic arithmetic (✅ BASIC - uses Python float internally)
engine = fplib.ArithmeticEngine()
result = engine.add(a, fplib.FP32(1.0))
print(f"3.14159 + 1.0 = {result.to_float()}")

# Convenience functions (✅ WORKING)
x = fplib.fp32(2.718)
y = fplib.bf16(3.141)
z = fplib.fp16(1.414)
```

### 🔄 Planned Enhanced API

```python
# Full arithmetic with proper rounding (PLANNED)
engine = ArithmeticEngine(
    rounding=RoundingMode.NEAREST_EVEN,
    flush_to_zero=True
)
result = engine.add(a, b)  # Proper FP arithmetic, not Python float

# PyTorch integration (PLANNED)
comparison = fplib.compare_with_pytorch('add', 3.14159, 2.71828)

# Detailed analysis (PLANNED) 
layout = a.get_bit_layout()  # Detailed bit field breakdown
values = a.get_decoded_values()  # Human-readable analysis
```

### PyTorch Comparison

```python
from fp_formats import PyTorchBridge
import torch

bridge = PyTorchBridge()

# Compare addition operation
comparison = bridge.compare_operation('add', 3.14159, 2.71828)
print(f"Library result: {comparison['library_result']}")
print(f"PyTorch result: {comparison['pytorch_result']}")
print(f"Difference: {comparison['absolute_error']}")

# Validate format conversion
values = [1.0, 2.0, 3.14159, float('inf'), float('nan')]
validation = bridge.validate_conversion(values, FP32, FP16)
```

### Hardware Simulation

```python
from fp_formats import HardwareBehavior

# Simulate NVIDIA-style FPU (FTZ enabled)
gpu_fpu = HardwareBehavior(flush_to_zero=True, supports_denormals=False)
result = gpu_fpu.simulate_add(a, b)

print(f"Result: {result['result'].to_float()}")
print(f"Cycles: {result['cycles']}")
print(f"Exceptions: {result['exceptions']}")

# Compare hardware costs
cost_fp32 = gpu_fpu.get_hardware_cost_estimate(FP32)
cost_bf16 = gpu_fpu.get_hardware_cost_estimate(BF16)
print(f"BF16 multiplier is {cost_fp32['multiplier_area_relative'] / cost_bf16['multiplier_area_relative']:.1f}x smaller")
```

## Configuration Options

### Global Configuration

```python
from fp_formats import config

# Set global defaults
config.set_default_rounding(RoundingMode.NEAREST_EVEN)
config.set_flush_to_zero(False)
config.set_pytorch_comparison_enabled(True)
config.set_hardware_simulation_enabled(True)

# Enable detailed logging for educational purposes
config.set_verbose_operations(True)  # Shows step-by-step arithmetic
```

### Per-Operation Configuration

```python
# Different engines for different use cases
ieee_compliant = ArithmeticEngine(
    rounding_mode=RoundingMode.NEAREST_EVEN,
    flush_to_zero=False,
    denormals_are_zero=False
)

gpu_optimized = ArithmeticEngine(
    rounding_mode=RoundingMode.NEAREST_EVEN,
    flush_to_zero=True,
    denormals_are_zero=True
)

ml_training = ArithmeticEngine(
    rounding_mode=RoundingMode.STOCHASTIC,
    flush_to_zero=True,
    denormals_are_zero=True
)
```

## Testing and Validation

### Test Coverage Requirements

1. **Bit-level accuracy**: All operations produce bit-exact results
2. **Special case handling**: NaN, infinity, zero, subnormal behavior
3. **Rounding mode compliance**: All IEEE-754 rounding modes
4. **PyTorch compatibility**: Match PyTorch results where applicable
5. **Edge case robustness**: Overflow, underflow, precision limits
6. **Format conversion accuracy**: Minimal precision loss in conversions

### Validation Against Known Results

```python
# Test against known reference implementations
from fp_formats.testing import ReferenceValidator

validator = ReferenceValidator()
validator.test_against_ieee754_spec()  # Official test vectors
validator.test_against_pytorch()       # PyTorch consistency
validator.test_against_numpy()         # NumPy consistency
validator.test_hardware_models()       # Against hardware simulators
```

## Performance Considerations

1. **Fast Path Optimization**: Common operations (FP32 arithmetic) use optimized code paths
2. **Lazy Evaluation**: Expensive operations (detailed analysis) only computed when requested
3. **Caching**: Repeated conversions and computations cached when beneficial
4. **NumPy Integration**: Use NumPy arrays for bulk operations when possible
5. **Optional C Extensions**: Performance-critical sections can be implemented in C/Cython

## Extension Points

1. **Custom Formats**: Easy to add new floating-point formats
2. **Custom Rounding**: Pluggable rounding mode implementations
3. **Hardware Models**: Different FPU behavior models
4. **Analysis Tools**: Custom precision analysis and visualization
5. **Export Formats**: Different output formats for visualization tools

## 📋 Implementation Priority

Based on the current working foundation, the recommended implementation order is:

1. **Complete Core Arithmetic** (Priority 1)
   - IEEE-compliant addition/subtraction with proper alignment and normalization
   - Multiplication with correct rounding
   - All IEEE-754 rounding modes implementation

2. **FP8 Support** (Priority 2) 
   - E4M3 and E5M2 formats for modern AI applications
   - Scaling factor support for training

3. **PyTorch Integration** (Priority 3)
   - Validation against PyTorch operations
   - Tensor import/export functionality

4. **Web Interface** (Priority 4)
   - Interactive visualizers using the working core library
   - Educational tools and bit layout displays

This specification provides a comprehensive foundation for implementing a full-featured floating-point arithmetic library that serves both educational and practical purposes while maintaining compatibility with modern ML frameworks.
 
 
 
 