"""The model. It is pure: the same parameters and seed always give the same result."""
import math

import numpy as np

DEFAULTS = {"steps": 1000, "drift": 0.0, "noise": 1.0}


def simulate(params: dict, seed: int) -> dict:
    """An example, a random walk: each step adds `drift` and a normal number of standard deviation `noise`."""
    unknown = sorted(set(params) - set(DEFAULTS))
    if unknown:
        raise ValueError("unknown parameter: " + ", ".join(unknown))
    values = {**DEFAULTS, **params}
    steps, drift, noise = values["steps"], values["drift"], values["noise"]
    if type(steps) is not int or steps < 1:
        raise ValueError("steps must be a whole number over 0")
    for name, value in (("drift", drift), ("noise", noise)):
        if type(value) not in (int, float) or not math.isfinite(value):
            raise ValueError(name + " must be a number")
    if noise < 0:
        raise ValueError("noise must not be negative")
    rng = np.random.default_rng(seed)
    path = np.cumsum(drift + noise * rng.standard_normal(steps))
    return {"final": float(path[-1]), "largest": float(path.max())}
