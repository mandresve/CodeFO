# Task `base-routes`: the @ITEM@ routes on the store

Size: medium
Kind: code
Depends on: base-store base-errors

**Context budget:** read `app/main.py`, `app/store.py`, `app/errors.py` and `tests/test_health.py`, once each.

**Rule.** A router at `/@ITEM@`, on the store at `app.state.db_path`:

| Method | Path | Returns |
|---|---|---|
| `GET` | `/@ITEM@` | the list, by id |
| `POST` | `/@ITEM@` | 201, the new one |
| `GET` | `/@ITEM@/{id}` | the one; 404 when it is not there |
| `PATCH` | `/@ITEM@/{id}` | the renamed one; 404 when it is not there |
| `DELETE` | `/@ITEM@/{id}` | 204; 404 when it is not there |

The body of `POST` and `PATCH` is `{"name": "..."}`. A name that is not 1 to 200 characters is 422, as in `base-errors`.

**Code.** A new file, `app/items.py` with a `router`. In `app/main.py`, `create_app` includes it, before `install(app)`.

**Tests.** `tests/test_items.py`, with the `client` fixture: `test_create_then_list`, `test_get_one`,
`test_unknown_id_is_404`, `test_rename`, `test_delete_is_204_and_gone`, `test_bad_name_is_422`,
`test_delete_unknown_id_is_404`.

**Out of scope.** Other resources, pagination, filters.

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
