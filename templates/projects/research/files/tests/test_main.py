import json

from app.__main__ import main


def test_run_prints_one_line_of_json(capsys):
    assert main(["run", "example", "--seed", "3"]) == 0
    out = capsys.readouterr().out
    assert out.count("\n") == 1
    assert set(json.loads(out)) == {"final", "largest"}


def test_a_study_that_does_not_exist(capsys):
    assert main(["run", "nope"]) == 1
    assert capsys.readouterr().err == "@SLUG@: no study nope in studies/\n"
