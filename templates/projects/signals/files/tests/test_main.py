from app.__main__ import main


def test_it_says_what_the_recording_has(capsys):
    assert main() == 0
    assert capsys.readouterr().out == "S01: 10.0 s, 1 channel at 250 Hz, 10 peaks\n"
