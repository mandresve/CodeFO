"""Signals made here, whose right answer is known. Every algorithm is tried on them first."""
import numpy as np

from app.recording import Recording

FIRST_PULSE_S = 0.5
PULSE_SD_S = 0.02


def pulses(subject, seed, rate_hz=250.0, seconds=10.0, bpm=60.0, noise=0.05):
    """A pulse of 1 mV for each beat, plus noise. Returns the recording and the sample of each peak."""
    samples = round(seconds * rate_hz)
    peaks = np.round(np.arange(FIRST_PULSE_S, seconds, 60.0 / bpm) * rate_hz).astype(int)
    peaks = peaks[peaks < samples]
    time_s = np.arange(samples) / rate_hz
    signal = np.random.default_rng(seed).normal(scale=noise, size=samples)
    for peak in peaks:
        signal += np.exp(-0.5 * ((time_s - peak / rate_hz) / PULSE_SD_S) ** 2)
    return Recording(subject, signal[:, None], rate_hz, ("pulse",), ("mV",)), peaks
