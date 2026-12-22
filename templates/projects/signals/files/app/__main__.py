"""For now, what a synthetic recording has."""
import sys

from app.synthetic import pulses


def main():
    recording, peaks = pulses("S01", seed=0)
    count = len(recording.channels)
    print("%s: %.1f s, %d channel%s at %g Hz, %d peaks" % (
        recording.subject, recording.duration_s, count, "" if count == 1 else "s", recording.rate_hz, len(peaks)))
    return 0


if __name__ == "__main__":
    sys.exit(main())
