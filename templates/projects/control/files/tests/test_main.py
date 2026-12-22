from app.__main__ import main


def test_the_example(capsys):
    assert main() == 0
    assert capsys.readouterr().out == "output 0.800, error 0.200\n"
