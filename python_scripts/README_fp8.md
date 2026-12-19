# FP8 support in this repository

The package now exposes real FP8 classes through the public API:

- `fplib.FP8E4M3`
- `fplib.FP8E5M2`
- `fplib.FP8` (compatibility alias)

Example:

```python
import fplib

value = fplib.FP8E4M3(1.5)
print(value.to_float())
print(value.binary)
```

You can also run the example script:

```bash
python examples/example_fp8.py
```
