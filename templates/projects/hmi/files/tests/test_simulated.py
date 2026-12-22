from app.checksum import with_sum
from app.simulated import SimulatedBoard


class Clock:
    now = 100.0

    def __call__(self):
        return self.now


def make():
    clock = Clock()
    return clock, SimulatedBoard(clock)


def test_a_reading_every_100_ms():
    clock, board = make()
    assert board.read_lines() == []
    clock.now += 0.25
    assert board.read_lines() == [with_sum("T,100,20000"), with_sum("T,200,20000")]
    assert board.read_lines() == []


def test_the_value_goes_to_the_target():
    clock, board = make()
    board.write_line(with_sum("S,30000"))
    clock.now += 0.1
    assert board.read_lines() == [with_sum("A,S"), with_sum("T,100,21000")]
    clock.now += 60
    assert board.read_lines()[-1] == with_sum("T,60100,30000")


def test_orders_that_are_refused_change_nothing():
    clock, board = make()
    for body, answer in [("S,100001", "E,range"), ("S,-1", "E,range"), ("S,x", "E,format"), ("Q", "E,format")]:
        board.write_line(with_sum(body))
        assert board.read_lines() == [with_sum(answer)]
    board.write_line("S,30000*00")
    clock.now += 0.1
    assert board.read_lines() == [with_sum("T,100,20000")]


def test_it_answers_that_it_is_there():
    _, board = make()
    board.write_line("P*50")
    assert board.read_lines() == [with_sum("A,P")]
