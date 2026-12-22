"""The simplest answer there is. A model that does not beat it is worth nothing."""
import numpy as np


class MostFrequent:
    """Always says the class that was seen most; the lowest one in a tie."""

    def fit(self, x, y):
        classes, counts = np.unique(y, return_counts=True)
        self.answer_ = classes[np.argmax(counts)]
        return self

    def predict(self, x):
        return np.full(len(x), self.answer_)
