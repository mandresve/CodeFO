"""A board that is not there: its readings go slowly to the target. The real link has the same three methods."""
import time

from app.checksum import body_of, with_sum

PERIOD_MS = 100
FIRST_VALUE = 20000
HIGHEST_TARGET = 100000


class SimulatedBoard:
    def __init__(self, clock=time.monotonic):
        self._clock = clock
        self._start = clock()
        self._sent = 0
        self._value = FIRST_VALUE
        self._target = FIRST_VALUE
        self._answers = []

    def read_lines(self):
        """The answers, and the readings that are due since the last call."""
        lines, self._answers = self._answers, []
        elapsed_ms = round((self._clock() - self._start) * 1000)
        while (self._sent + 1) * PERIOD_MS <= elapsed_ms:
            self._sent += 1
            missing = self._target - self._value
            self._value += int(missing / 10) or missing
            lines.append(with_sum("T,%d,%d" % (self._sent * PERIOD_MS, self._value)))
        return lines

    def write_line(self, line):
        body = body_of(line)
        if body is None:
            return
        letter, _, value = body.partition(",")
        if body == "P":
            self._answers.append(with_sum("A,P"))
        elif letter == "S" and value.lstrip("-").isdigit():
            if 0 <= int(value) <= HIGHEST_TARGET:
                self._target = int(value)
                self._answers.append(with_sum("A,S"))
            else:
                self._answers.append(with_sum("E,range"))
        else:
            self._answers.append(with_sum("E,format"))

    def close(self):
        self._answers = []
