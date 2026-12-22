import numpy as np

from app.data import example


def test_the_shapes():
    data = example(0)
    assert data.x.shape == (300, 4)
    assert data.y.shape == data.groups.shape == (300,)
    assert set(data.y) == {0, 1}
    assert np.unique(data.groups, return_counts=True)[1].tolist() == [10] * 30


def test_the_same_seed_gives_the_same_data():
    assert np.array_equal(example(3).x, example(3).x)
    assert np.array_equal(example(3).y, example(3).y)
    assert not np.array_equal(example(3).x, example(4).x)


def test_the_first_two_columns_say_the_class():
    data = example(0)
    assert ((data.x[:, 0] + data.x[:, 1] > 0) == data.y).mean() > 0.8
