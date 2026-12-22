# Task `base-detect`: how many events were found, and how near

Size: medium
Kind: code

**Context budget:** read `app/synthetic.py` and `tests/test_synthetic.py`, once each.

**Rule.** A found event and one of the reference make a pair when they are within the tolerance (its edge counts). Each one is in one pair at most. The nearest pairs are made first; in a tie, the earlier reference, then the earlier found one.

**Code.** A new file, `app/events.py`: `match(found, reference, tolerance_s, rate_hz)`, with sample numbers in any order, returns a frozen dataclass `Match`: `pairs` (list of `(found, reference)`, by reference), `hits`, `misses`, `extra`, `sensitivity`, `precision`, `f1`, `error_ms` (mean of found less reference) and
`error_sd_ms` (n - 1). What has nothing to divide is `None`, never 0 nor 1; `error_sd_ms` needs two pairs. A repeated number in either list, a negative tolerance or a rate that is not over 0 is a `ValueError`.

**Tests.** `tests/test_events.py`: `test_a_table_by_hand` (at 1000 Hz, 50 ms: found 100, 210, 500, 900; reference 105, 200, 300, 905: 3 hits, 1 miss, 1 extra, errors -5, 10, -5), `test_each_one_is_used_once`, `test_the_nearest_wins`, `test_the_edge_of_the_tolerance`, `test_nothing_found`, `test_nothing_to_find`, `test_both_empty`,
`test_the_order_does_not_matter`, `test_what_is_refused`, `test_the_peaks_of_a_synthetic_signal_match_themselves`.

**Out of scope.** A detector: the captain writes that task with the user, for your signal.

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
