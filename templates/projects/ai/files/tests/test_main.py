import re

from app.__main__ import main


def test_it_prints_the_data_and_its_baseline(capsys):
    assert main(["--seed", "0"]) == 0
    line = capsys.readouterr().out
    found = re.fullmatch(r"300 rows, 4 columns, baseline accuracy (0\.\d\d)\n", line)
    assert found and 0.5 <= float(found.group(1)) < 0.7
