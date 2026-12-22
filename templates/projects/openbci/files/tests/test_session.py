import time

import pytest

pytest.importorskip("brainflow.board_shim", reason="BrainFlow cannot be loaded here", exc_type=Exception)

from app.__main__ import main  # noqa: E402
from app.session import BoardError, Session  # noqa: E402


def test_the_synthetic_board_gives_samples_and_marks():
    with Session("synthetic") as session:
        time.sleep(0.3)
        session.mark(7)
        time.sleep(0.3)
        data = session.read()
        layout = session.layout
    assert data.shape[1] > 50
    marks = data[layout.marker]
    assert marks[marks != 0].tolist() == [7]


def test_a_mark_cannot_be_0():
    with Session("synthetic") as session:
        with pytest.raises(ValueError):
            session.mark(0)


def test_it_is_released_after_an_error():
    with pytest.raises(RuntimeError):
        with Session("synthetic"):
            raise RuntimeError("something else")
    with Session("synthetic") as session:
        assert session.read() is not None


def test_a_board_that_is_not_there_says_what_to_check():
    with pytest.raises(BoardError, match="switched on"):
        with Session("cyton", "/dev/there-is-no-such-port"):
            pass


def test_the_program(capsys):
    assert main(["--seconds", "0.3"]) == 0
    assert capsys.readouterr().out.startswith("synthetic: 16 channels at 250 Hz, ")
