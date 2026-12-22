import pytest

pytest.importorskip("brainflow.board_shim", reason="BrainFlow cannot be loaded here", exc_type=Exception)

from app.boards import BOARDS, describe  # noqa: E402

KNOWN = {"synthetic": (250, 16), "cyton": (250, 8), "ganglion": (200, 4), "cyton-daisy": (125, 16), "ganglion-native": (200, 4)}


@pytest.mark.parametrize("name", sorted(BOARDS))
def test_the_rate_and_channels_of_each_board(name):
    layout = describe(name)
    assert (layout.rate_hz, len(layout.signal)) == KNOWN[name]
    assert len({layout.package, layout.time, layout.marker}) == 3


def test_a_board_that_does_not_exist():
    with pytest.raises(ValueError, match="cyton-daisy"):
        describe("nope")
