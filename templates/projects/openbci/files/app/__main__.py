"""Read a board for some seconds and say what came."""
import argparse
import sys
import time

from app.boards import BOARDS
from app.session import BoardError, Session


def main(argv=None):
    parser = argparse.ArgumentParser(prog="@SLUG@")
    parser.add_argument("--board", choices=sorted(BOARDS), default="synthetic")
    parser.add_argument("--port", help="the serial port of the dongle")
    parser.add_argument("--seconds", type=float, default=2.0)
    args = parser.parse_args(argv)
    try:
        with Session(args.board, args.port) as session:
            time.sleep(args.seconds)
            samples = session.read().shape[1]
            layout = session.layout
    except BoardError as error:
        print("@SLUG@: " + str(error), file=sys.stderr)
        return 1
    print("%s: %d channels at %d Hz, %d samples" % (args.board, len(layout.signal), layout.rate_hz, samples))
    return 0


if __name__ == "__main__":
    sys.exit(main())
