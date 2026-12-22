# Task `base-errors`: every error is one shape with a code

Size: small
Kind: code

**Context budget:** read `app/main.py` and `tests/test_health.py`, once each.

**Rule.** `install(app)` adds handlers so that every error of the app is `{"error": {"code": "...", "message": "..."}}`.
The codes: 404 `not_found`, 405 `method_not_allowed`, 422 `invalid` (the message names the first wrong field),
any other exception 500 `internal` with the message `internal error`, the traceback only in the log.

**Code.** A new file, `app/errors.py` with `install(app)`. In `app/main.py`, `create_app` calls it, after the routes.
The handlers are for `starlette.exceptions.HTTPException` (FastAPI's own class misses the 404 of an unknown path), `fastapi.exceptions.RequestValidationError` and `Exception`. Another status keeps its number, with the code `error`.

**Tests.** `tests/test_errors.py`, with the `client` fixture and a route added in the test where a path is needed:
`test_not_found_is_a_code_and_message`, `test_method_not_allowed_is_a_code`, `test_invalid_names_the_first_wrong_field`
(two wrong fields; the message names the first), `test_internal_error_hides_the_traceback` (a route that raises, with
`TestClient(app, raise_server_exceptions=False)`, or the test client raises it again; the body is the one shape, without the traceback).

**Out of scope.** Routes (task `base-routes`), logging setup, other error shapes.

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
