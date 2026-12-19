import math

import fplib


def test_fp8_e4m3_round_trip_is_available():
    value = fplib.FP8E4M3(1.5)
    assert value.to_float() == 1.5
    assert value.binary.startswith("0 ")


def test_fp8_e5m2_handles_special_values():
    zero = fplib.FP8E5M2(0.0)
    inf = fplib.FP8E5M2(float("inf"))
    nan = fplib.FP8E5M2(float("nan"))

    assert zero.is_zero()
    assert inf.is_infinity()
    assert nan.is_nan()


def test_engine_can_add_fp8_values():
    engine = fplib.ArithmeticEngine()
    result = engine.add(fplib.FP8E4M3(1.0), fplib.FP8E4M3(2.0))
    assert result.to_float() == 3.0
