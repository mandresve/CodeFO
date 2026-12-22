import numpy as np

from app.baseline import MostFrequent


def test_it_says_the_most_frequent_class():
    model = MostFrequent().fit(np.zeros((5, 1)), np.array([2, 7, 7, 2, 7]))
    assert model.predict(np.zeros((3, 1))).tolist() == [7, 7, 7]


def test_a_tie_is_the_lowest():
    assert MostFrequent().fit(None, np.array([5, 1, 5, 1])).predict([0]).tolist() == [1]
