import numpy as np
import pytest

from app.recording import Recording

GOOD = {"subject": "S01", "signal": np.zeros((500, 2)), "rate_hz": 250.0, "channels": ("a", "b"), "units": ("mV", "g")}


def test_a_good_one():
    recording = Recording(**GOOD)
    assert recording.duration_s == 2.0
    assert recording.signal.dtype == np.float64


def test_a_lost_sample_is_allowed():
    signal = np.zeros((3, 2))
    signal[1, 0] = np.nan
    assert np.isnan(Recording(**{**GOOD, "signal": signal}).signal).sum() == 1


@pytest.mark.parametrize("name, value, message", [
    ("signal", np.zeros(500), "two dimensions"),
    ("channels", ("a",), "1 names for 2 channels"),
    ("channels", ("a", "a"), "repeated"),
    ("units", ("mV",), "1 units for 2 channels"),
    ("rate_hz", 0, "rate_hz"),
    ("rate_hz", float("nan"), "rate_hz"),
])
def test_what_is_refused_says_why(name, value, message):
    with pytest.raises(ValueError, match=message):
        Recording(**{**GOOD, name: value})
