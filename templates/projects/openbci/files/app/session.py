"""A session with a board. It is always stopped and released, also after an error."""
from brainflow.board_shim import BoardShim, BrainFlowInputParams
from brainflow.exit_codes import BrainFlowError

from app.boards import BOARDS, describe

CHECK = "check that it is switched on, its battery, the port, and that the OpenBCI GUI is closed"


class BoardError(Exception):
    """The board does not answer. The message says what to look at."""


class Session:
    """`with Session("cyton", "/dev/ttyUSB0") as session:` starts the stream, and ends it."""

    def __init__(self, name, serial_port=None):
        self.layout = describe(name)
        self._name = name
        params = BrainFlowInputParams()
        params.serial_port = serial_port or ""
        BoardShim.disable_board_logger()
        self._board = BoardShim(BOARDS[name], params)

    def __enter__(self):
        try:
            self._board.prepare_session()
            self._board.start_stream()
        except BrainFlowError as error:
            self._release()
            raise BoardError("%s does not answer: %s (%s)" % (self._name, CHECK, error)) from error
        return self

    def __exit__(self, *_):
        try:
            self._board.stop_stream()
        except BrainFlowError:
            pass
        self._release()

    def _release(self):
        if self._board.is_prepared():
            self._board.release_session()

    def read(self):
        """What has come since the last time: rows (see `layout`) x samples."""
        return self._board.get_board_data()

    def mark(self, value):
        """Leave a mark in the signal, now. 0 means no mark, so it is refused."""
        if value == 0:
            raise ValueError("a mark cannot be 0")
        self._board.insert_marker(float(value))
