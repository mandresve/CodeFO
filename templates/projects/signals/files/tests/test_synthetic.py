import numpy as np

from app.synthetic import pulses


def test_the_peaks_are_where_it_says():
    recording, peaks = pulses("S01", seed=0, noise=0.0)
    signal = recording.signal[:, 0]
    assert peaks.tolist() == [125 + 250 * beat for beat in range(10)]
    for peak in peaks:
        assert np.argmax(signal[peak - 50:peak + 50]) == 50
        assert abs(signal[peak] - 1.0) < 1e-6


def test_the_same_seed_gives_the_same_signal():
    first, again, other = (pulses("S01", seed=seed)[0].signal for seed in (1, 1, 2))
    assert np.array_equal(first, again)
    assert not np.array_equal(first, other)
