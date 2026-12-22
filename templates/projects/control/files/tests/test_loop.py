import math

import numpy as np
import pytest

from app.loop import run
from app.plant import FirstOrder
from app.proportional import Proportional


def one(now):
    return 1.0


def test_the_final_error_of_a_proportional_controller():
    result = run(Proportional(4.0, -10.0, 10.0), FirstOrder(2.0, 1.0), one, seconds=20.0, dt_s=0.01)
    assert result.target[-1] - result.output[-1] == pytest.approx(1 / (1 + 4.0 * 2.0))
    assert len(result.time_s) == 2000


def test_the_control_stays_inside_its_limits():
    result = run(Proportional(100.0, -1.0, 2.0), FirstOrder(1.0, 1.0), lambda now: 5.0 if now < 2 else -5.0, seconds=4.0, dt_s=0.01)
    assert result.control.max() == 2.0
    assert result.control.min() == -1.0


def test_a_measurement_that_is_not_a_number_gives_the_lowest_output():
    assert Proportional(1.0, 0.0, 10.0).step(5.0, math.nan, 0.1) == 0.0


def test_a_disturbance_moves_the_output():
    calm = run(Proportional(4.0, -10.0, 10.0), FirstOrder(1.0, 1.0), one, 10.0, 0.01)
    pushed = run(Proportional(4.0, -10.0, 10.0), FirstOrder(1.0, 1.0), one, 10.0, 0.01, disturbance=lambda now: 0.5)
    assert pushed.output[-1] - calm.output[-1] == pytest.approx(0.1)


def test_the_same_seed_gives_the_same_noise():
    runs = [run(Proportional(4.0, 0.0, 10.0), FirstOrder(1.0, 1.0), one, 1.0, 0.01, noise=0.1, seed=seed).control for seed in (1, 1, 2)]
    assert np.array_equal(runs[0], runs[1])
    assert not np.array_equal(runs[0], runs[2])
