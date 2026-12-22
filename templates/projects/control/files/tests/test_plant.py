import math

import pytest

from app.plant import FirstOrder


@pytest.mark.parametrize("steps", [1, 10, 1000])
def test_it_follows_its_formula_with_any_step(steps):
    plant = FirstOrder(gain=2.0, time_constant_s=3.0)
    for _ in range(steps):
        plant.step(1.5, 6.0 / steps)
    assert plant.output == pytest.approx(3.0 * (1 - math.exp(-2)))


def test_the_delay():
    plant = FirstOrder(gain=1.0, time_constant_s=1.0, delay_s=0.3)
    outputs = [plant.step(1.0, 0.1) for _ in range(4)]
    assert outputs[:3] == [0.0, 0.0, 0.0]
    assert outputs[3] == pytest.approx(1 - math.exp(-0.1))


def test_reset():
    plant = FirstOrder(gain=1.0, time_constant_s=1.0, delay_s=0.1)
    plant.step(5.0, 0.1)
    plant.reset(2.0)
    assert plant.output == 2.0
    assert plant.step(0.0, 0.1) == pytest.approx(2.0 * math.exp(-0.1))


@pytest.mark.parametrize("name, value", [("time_constant_s", 0), ("delay_s", -1), ("gain", math.nan)])
def test_bad_parameters_are_named(name, value):
    with pytest.raises(ValueError, match=name):
        FirstOrder(**{"gain": 1.0, "time_constant_s": 1.0, name: value})
