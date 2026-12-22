"""An example: a proportional controller that takes a first order plant to 1."""
import sys

from app.loop import run
from app.plant import FirstOrder
from app.proportional import Proportional


def main():
    result = run(Proportional(gain=4.0, low=0.0, high=10.0), FirstOrder(gain=1.0, time_constant_s=2.0), lambda now: 1.0, seconds=20.0, dt_s=0.05)
    print("output %.3f, error %.3f" % (result.output[-1], result.target[-1] - result.output[-1]))
    return 0


if __name__ == "__main__":
    sys.exit(main())
