"""Open the panel. For now the board is always a simulated one."""
import sys

from PySide6 import QtWidgets

from app.simulated import SimulatedBoard
from app.window import MainWindow


def main():
    application = QtWidgets.QApplication(sys.argv)
    window = MainWindow(SimulatedBoard(), "@NAME@ (simulated)")
    window.show()
    return application.exec()


if __name__ == "__main__":
    sys.exit(main())
