"""What is controlled, simulated. Change it for the one of your project, measured or identified (docs/CONTROL.md)."""
import math
from collections import deque


class FirstOrder:
    """`time_constant_s * y' + y = gain * u`, with the input late by `delay_s`. Exact while the input does not change within a step."""

    def __init__(self, gain, time_constant_s, delay_s=0.0):
        if not math.isfinite(gain):
            raise ValueError("gain must be a number")
        if not (math.isfinite(time_constant_s) and time_constant_s > 0):
            raise ValueError("time_constant_s must be over 0")
        if not (math.isfinite(delay_s) and delay_s >= 0):
            raise ValueError("delay_s must not be negative")
        self.gain = gain
        self.time_constant_s = time_constant_s
        self.delay_s = delay_s
        self.reset()

    def reset(self, output=0.0):
        self.output = output
        self._late = deque()

    def step(self, control, dt_s):
        """Move on `dt_s` with this input, and return the new output. The delay is rounded to whole steps."""
        if not dt_s > 0:
            raise ValueError("dt_s must be over 0")
        self._late.append(control)
        arrived = self._late.popleft() if len(self._late) > round(self.delay_s / dt_s) else 0.0
        final = self.gain * arrived
        self.output = final + (self.output - final) * math.exp(-dt_s / self.time_constant_s)
        return self.output
