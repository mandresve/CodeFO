"""The command line. For now, the example data and its baseline."""
import argparse
import sys

from app.baseline import MostFrequent
from app.data import example


def main(argv=None):
    parser = argparse.ArgumentParser(prog="@SLUG@")
    parser.add_argument("--seed", type=int, default=0)
    args = parser.parse_args(argv)
    data = example(args.seed)
    answers = MostFrequent().fit(data.x, data.y).predict(data.x)
    accuracy = float((answers == data.y).mean())
    print("%d rows, %d columns, baseline accuracy %.2f" % (*data.x.shape, accuracy))
    return 0


if __name__ == "__main__":
    sys.exit(main())
