# Task `base-session`: what the player practised, step by step

Size: medium
Kind: code

Only for a serious game: the captain deletes this task when the game only entertains.

**Context budget:** read `src/core/world.h`, `tests/test_world.cpp` and `tests/check.h`, once each.

**Rule.** A session keeps what happened, in order, with a code and never a name. An event that does not fit is refused and changes nothing.

**Code.** A new file pair, `src/core/session.h` and `src/core/session.cpp`: `class Session`:
- `explicit Session(std::string code)`: 8 characters of `a-z0-9`, else `ok()` is false and it refuses everything. The caller makes the code, at random.
- `bool start_goal(const std::string& id, std::uint64_t tick)`, `bool attempt(const std::string& id, std::uint64_t tick, bool right)`, `bool finish_goal(const std::string& id, std::uint64_t tick)`. An `id` is 1 to 40 characters of `a-z0-9-`. False for: a tick before the last one; a goal that starts twice; an attempt or an end
  of one that has not started or has finished. Several goals can be open.
- `std::string to_csv() const`: `session,goal,event,tick,right`, then a line for each event (`start`, `attempt`, `finish`; `right` is `1`, `0` or empty), each with `\n`.
- `struct GoalSummary { std::string id; int attempts; int right; bool finished; std::uint64_t ticks; };` and `std::vector<GoalSummary> summary() const`, in the order they started; `ticks` from the start to the end, 0 if it has not finished.

**Tests.** `tests/test_session.cpp`: `test_the_csv_by_hand`, `test_the_summary_by_hand` (two goals at once), `test_time_never_goes_back`, `test_events_out_of_order_change_nothing` (compare the CSV), `test_bad_ids`, `test_a_code_that_could_be_a_name_is_refused` (`Ana`, `ana maria`, empty).

**Out of scope.** Writing the file, showing it, sending it anywhere.

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
