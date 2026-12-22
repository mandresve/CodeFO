"""A signal, with everything that is needed to read it."""
from dataclasses import dataclass
from typing import Tuple

import numpy as np


@dataclass(frozen=True)
class Recording:
    """One recording of one subject. NaN is a lost sample."""

    subject: str  # a code, S01: never a name
    signal: np.ndarray  # samples x channels
    rate_hz: float
    channels: Tuple[str, ...]
    units: Tuple[str, ...]  # one for each channel: "mV", "deg/s"

    def __post_init__(self):
        signal = np.asarray(self.signal, dtype=np.float64)
        if signal.ndim != 2:
            raise ValueError("signal must have two dimensions, samples x channels")
        object.__setattr__(self, "signal", signal)
        object.__setattr__(self, "channels", tuple(self.channels))
        object.__setattr__(self, "units", tuple(self.units))
        count = signal.shape[1]
        if len(self.channels) != count:
            raise ValueError("channels: %d names for %d channels" % (len(self.channels), count))
        if len(set(self.channels)) != count:
            raise ValueError("channels: a repeated name")
        if len(self.units) != count:
            raise ValueError("units: %d units for %d channels" % (len(self.units), count))
        if not (np.isfinite(self.rate_hz) and self.rate_hz > 0):
            raise ValueError("rate_hz must be over 0")

    @property
    def duration_s(self) -> float:
        return len(self.signal) / self.rate_hz
