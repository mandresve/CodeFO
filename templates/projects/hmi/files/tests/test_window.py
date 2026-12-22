import os

import pytest

os.environ.setdefault("QT_QPA_PLATFORM", "offscreen")
QtWidgets = pytest.importorskip("PySide6.QtWidgets", reason="Qt cannot be loaded here", exc_type=ImportError)

from app.checksum import with_sum  # noqa: E402
from app.window import MainWindow  # noqa: E402


class FakeBoard:
    def __init__(self):
        self.lines = []
        self.closed = False

    def read_lines(self):
        lines, self.lines = self.lines, []
        return lines

    def close(self):
        self.closed = True


@pytest.fixture(scope="module")
def application():
    yield QtWidgets.QApplication.instance() or QtWidgets.QApplication([])


def test_it_shows_the_last_value(application):
    board = FakeBoard()
    window = MainWindow(board)
    assert window.value.text() == "no readings yet"
    board.lines = [with_sum("T,100,23750"), with_sum("T,200,-5"), "T,300,9*00", with_sum("A,S")]
    window.refresh()
    assert window.value.text() == "-0.005"


def test_closing_it_closes_the_board(application):
    board = FakeBoard()
    window = MainWindow(board)
    window.show()
    window.close()
    assert board.closed
