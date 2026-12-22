"""The window. It never waits for the board: a timer asks for what has come."""
from collections import deque

import pyqtgraph
from PySide6 import QtCore, QtWidgets

from app.checksum import body_of

POLL_MS = 50
SECONDS_SHOWN = 60
READINGS_PER_SECOND = 10


class MainWindow(QtWidgets.QMainWindow):
    def __init__(self, board, title="@NAME@"):
        super().__init__()
        self.setWindowTitle(title)
        self._board = board
        self._seconds = deque(maxlen=SECONDS_SHOWN * READINGS_PER_SECOND)
        self._values = deque(maxlen=SECONDS_SHOWN * READINGS_PER_SECOND)

        self.value = QtWidgets.QLabel("no readings yet")
        font = self.value.font()
        font.setPointSize(font.pointSize() * 3)
        self.value.setFont(font)
        self.value.setAccessibleName("Last value")

        plot = pyqtgraph.PlotWidget()
        plot.setLabel("bottom", "time", units="s")
        plot.setLabel("left", "value")
        self._curve = plot.plot([], [])

        page = QtWidgets.QWidget()
        layout = QtWidgets.QVBoxLayout(page)
        layout.addWidget(self.value)
        layout.addWidget(plot, 1)
        self.setCentralWidget(page)
        self.resize(900, 600)

        self._timer = QtCore.QTimer(self)
        self._timer.timeout.connect(self.refresh)
        self._timer.start(POLL_MS)

    def refresh(self):
        """Show the readings that have come since the last time."""
        news = False
        for line in self._board.read_lines():
            body = body_of(line)
            if body is None or not body.startswith("T,"):
                continue
            _, ms, value = body.split(",")
            self._seconds.append(int(ms) / 1000)
            self._values.append(int(value) / 1000)
            news = True
        if news:
            self.value.setText("%.3f" % self._values[-1])
            self._curve.setData(list(self._seconds), list(self._values))

    def closeEvent(self, event):
        self._timer.stop()
        self._board.close()
        super().closeEvent(event)
