import pytest

from app.model import simulate


def test_a_case_with_a_known_answer():
    assert simulate({"steps": 50, "drift": 1, "noise": 0}, 0) == {"final": 50.0, "largest": 50.0}
    assert simulate({"steps": 50, "drift": -1, "noise": 0}, 0) == {"final": -50.0, "largest": -1.0}


def test_the_same_seed_gives_the_same_result():
    assert simulate({}, 7) == simulate({}, 7)
    assert simulate({}, 7) != simulate({}, 8)


@pytest.mark.parametrize("name, value", [("steps", 0), ("steps", 1.5), ("steps", True), ("drift", "x"), ("drift", float("nan")), ("noise", -1), ("other", 1)])
def test_a_bad_parameter_is_named(name, value):
    with pytest.raises(ValueError, match=name):
        simulate({name: value}, 0)
