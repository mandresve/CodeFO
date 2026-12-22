import contextlib
import io

from app import __main__ as app_main


def run(*argv):
    """Run the program; return its exit code, what it printed, and its errors."""
    out, err = io.StringIO(), io.StringIO()
    with contextlib.redirect_stdout(out), contextlib.redirect_stderr(err):
        code = app_main.main(list(argv))
    return code, out.getvalue(), err.getvalue()


def test_counts_the_csv_files(tmp_path):
    (tmp_path / "a.csv").write_text("date,group,value\n")
    (tmp_path / "café.csv").write_text("date,group,value\n")
    (tmp_path / "notes.txt").write_text("not a table")
    assert run(str(tmp_path)) == (0, "2 raw files in " + str(tmp_path) + "\n", "")


def test_missing_folder_is_one_line_and_exits_with_1(tmp_path):
    missing = tmp_path / "nope"
    assert run(str(missing)) == (1, "", "@SLUG@: no folder " + str(missing) + "\n")
