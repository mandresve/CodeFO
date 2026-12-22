"""The command line: the report, from the raw files."""
import argparse
import sys
from pathlib import Path

from app import load


def build_parser():
    parser = argparse.ArgumentParser(prog="@SLUG@")
    parser.add_argument("raw", nargs="?", default="data/raw", help="the folder with the raw files")
    parser.add_argument("--out", default="out", help="the folder for the report")
    return parser


def main(argv=None):
    args = build_parser().parse_args(argv)
    try:
        raw = Path(args.raw)
        if not raw.is_dir():
            raise load.DataError("no folder " + args.raw)
        print(str(len(list(raw.glob("*.csv")))) + " raw files in " + args.raw)
        return 0
    except load.DataError as error:
        print("@SLUG@: " + str(error), file=sys.stderr)
        return 1


if __name__ == "__main__":
    sys.exit(main())
