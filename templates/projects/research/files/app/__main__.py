"""The command line: run STUDY reads studies/STUDY.json and prints one result."""
import argparse
import json
import sys
from pathlib import Path

from app.model import simulate

STUDIES = Path(__file__).resolve().parent.parent / "studies"


def build_parser():
    parser = argparse.ArgumentParser(prog="@SLUG@")
    commands = parser.add_subparsers(dest="command", required=True)
    run = commands.add_parser("run", help="one run of a study")
    run.add_argument("study")
    run.add_argument("--seed", type=int, default=0)
    return parser


def main(argv=None):
    args = build_parser().parse_args(argv)
    try:
        study = json.loads((STUDIES / (args.study + ".json")).read_text(encoding="utf-8"))
        print(json.dumps(simulate(study["params"], args.seed)))
        return 0
    except FileNotFoundError:
        print("@SLUG@: no study " + args.study + " in studies/", file=sys.stderr)
    except ValueError as error:
        print("@SLUG@: " + str(error), file=sys.stderr)
    return 1


if __name__ == "__main__":
    sys.exit(main())
