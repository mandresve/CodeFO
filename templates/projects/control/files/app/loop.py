"""A controller and a plant, together in time."""
from dataclasses import dataclass

import numpy as np


@dataclass(frozen=True)
class Run:
    time_s: np.ndarray
    target: np.ndarray
    output: np.ndarray
    control: np.ndarray


def run(controller, plant, target, seconds, dt_s, disturbance=None, noise=0.0, seed=0):
    """Simulate from rest. `target` and `disturbance` (added to the control) are functions of the time in seconds; `noise` is the
    standard deviation of what the sensor adds. `output` is the real one, at the start of each step."""
    rng = np.random.default_rng(seed)
    controller.reset()
    plant.reset()
    time_s = np.arange(round(seconds / dt_s)) * dt_s
    targets, outputs, controls = np.zeros((3, len(time_s)))
    for i, now in enumerate(time_s):
        targets[i] = target(now)
        outputs[i] = plant.output
        measured = plant.output + noise * rng.standard_normal()
        controls[i] = controller.step(targets[i], measured, dt_s)
        plant.step(controls[i] + (disturbance(now) if disturbance else 0.0), dt_s)
    return Run(time_s=time_s, target=targets, output=outputs, control=controls)
