"""The boards, by name. Rates and rows always come from BrainFlow, never written by hand."""
from dataclasses import dataclass
from typing import Tuple

from brainflow.board_shim import BoardShim

BOARDS = {
    "synthetic": -1,  # no board needed: signals made by BrainFlow
    "cyton": 0,
    "ganglion": 1,  # with its Bluetooth dongle
    "cyton-daisy": 2,
    "ganglion-native": 46,  # with the Bluetooth of the computer
}


@dataclass(frozen=True)
class Layout:
    """The rate, and the rows of what a board gives. The rows of EEG are in microvolts, whatever the electrodes are on."""

    rate_hz: int
    signal: Tuple[int, ...]
    accelerometer: Tuple[int, ...]  # empty when it has none
    package: int
    time: int
    marker: int


def describe(name: str) -> Layout:
    if name not in BOARDS:
        raise ValueError("no board " + name + "; there are " + ", ".join(sorted(BOARDS)))
    about = BoardShim.get_board_descr(BOARDS[name])
    return Layout(
        rate_hz=about["sampling_rate"],
        signal=tuple(about["eeg_channels"]),
        accelerometer=tuple(about.get("accel_channels", ())),
        package=about["package_num_channel"],
        time=about["timestamp_channel"],
        marker=about["marker_channel"],
    )
