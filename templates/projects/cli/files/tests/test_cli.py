import contextlib
import io
import unittest
from unittest import mock

from app import __version__, cli


def run(*argv):
    """Run the program; return its exit code, what it printed, and its errors."""
    out, err = io.StringIO(), io.StringIO()
    with contextlib.redirect_stdout(out), contextlib.redirect_stderr(err):
        try:
            code = cli.main(list(argv))
        except SystemExit as stop:  # argparse ends the program itself
            code = stop.code
    return code, out.getvalue(), err.getvalue()


class CliTest(unittest.TestCase):
    def test_info_shows_the_version(self):
        self.assertEqual(run("info"), (0, "@SLUG@ " + __version__ + "\n", ""))

    def test_unknown_command_exits_with_2(self):
        self.assertEqual(run("nonsense")[0], 2)

    def test_user_error_is_one_line_and_exits_with_1(self):
        with mock.patch.object(cli, "cmd_info", side_effect=cli.UserError("no luck")):
            self.assertEqual(run("info"), (1, "", "@SLUG@: no luck\n"))
