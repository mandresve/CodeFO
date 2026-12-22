"""The data that a model learns from, and an example made here."""
from dataclasses import dataclass

import numpy as np


@dataclass(frozen=True)
class Dataset:
    """Rows of `x`, the class of each one in `y`, and in `groups` what must stay together (a person, a machine, a day)."""

    x: np.ndarray
    y: np.ndarray
    groups: np.ndarray


def example(seed: int) -> Dataset:
    """300 rows in 30 groups. The class depends on the first two columns, with noise; the other two say nothing."""
    rng = np.random.default_rng(seed)
    x = rng.normal(size=(300, 4))
    y = (x[:, 0] + x[:, 1] + rng.normal(scale=0.5, size=300) > 0).astype(int)
    return Dataset(x=x, y=y, groups=np.repeat(np.arange(30), 10))
