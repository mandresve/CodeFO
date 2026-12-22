"""The command line. A command is a function that takes the parsed arguments and returns the exit code."""
import argparse
import sys

from app import __version__


class UserError(Exception):
    """Something the user can fix. main() prints it in one line, without a traceback, and exits with 1."""


def cmd_info(args):
    print("@SLUG@ " + __version__)
    return 0


def build_parser():
    parser = argparse.ArgumentParser(prog="@SLUG@")
    commands = parser.add_subparsers(dest="command", required=True)
    info = commands.add_parser("info", help="show the version")
    info.set_defaults(run=cmd_info)
    return parser


def main(argv=None):
    args = build_parser().parse_args(argv)
    try:
        return args.run(args)
    except UserError as error:
        print("@SLUG@: " + str(error), file=sys.stderr)
        return 1
