import pytest

from app.checksum import body_of, with_sum

EXAMPLES = ["T,1500,23750*63", "S,25000*48", "P*50", "A,S*3E", "E,range*16"]


@pytest.mark.parametrize("line", EXAMPLES)
def test_the_examples_of_the_protocol(line):
    body = line.split("*")[0]
    assert with_sum(body) == line
    assert body_of(line + "\r\n") == body


@pytest.mark.parametrize("line", ["", "P", "P*51", "P*5", "a,s*3e", "S,25000*4", "ñ*50"])
def test_a_line_without_a_right_sum_has_no_body(line):
    assert body_of(line) is None
