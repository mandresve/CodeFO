"""The smallest controller, and the pattern for the others: `reset()` and `step(target, measured, dt_s)`."""
import math


class Proportional:
    def __init__(self, gain, low, high):
        if not low < high:
            raise ValueError("low must be under high")
        self.gain = gain
        self.low = low
        self.high = high

    def reset(self):
        pass

    def step(self, target, measured, dt_s):
        """The output, always inside its limits. A measurement that is not a number gives the lowest one."""
        if not math.isfinite(measured):
            return self.low
        return min(max(self.gain * (target - measured), self.low), self.high)
