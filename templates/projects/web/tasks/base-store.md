# Task `base-store`: the rules of each @ITEM@, without any screen

Size: medium
Kind: code

**Context budget:** read `src/App.test.tsx`, once, for the style of a test. Nothing else is needed.

**Rule.** A list keeps every @ITEM@. Each has an `id` (whole number, 1 for the first, never used again, not even after a removal), a `name` (spaces
at both ends removed, 1 to 200 characters) and `done` (`false` at first). Two may have the same name.

**Code.** A new file, `src/store.ts`, without React and without `localStorage`:
- `export type Item = { id: number; name: string; done: boolean }` and `export type State = { nextId: number; items: Item[] }`.
- `export const empty: State = { nextId: 1, items: [] }`.
- `export type Action = { type: "add"; name: string } | { type: "toggle"; id: number } | { type: "remove"; id: number }`.
- `export function reduce(state: State, action: Action): State`. It never changes `state`. A bad name or an unknown id returns the same object.
- `export function parse(text: string | null): State`. The state in a JSON text; `empty` for `null`, for what is not JSON, and for any other shape
  (each field is checked; ids must be whole, over 0, different, and under `nextId`).

**Tests.** `src/store.test.ts`: `add trims the name and gives the next id`, `ids are not used again`, `a bad name returns the same state` (`""`, `"  "`,
201 letters), `toggle changes one and only one`, `remove takes one out`, `an unknown id returns the same state`, `the state given is never changed`
(freeze it and its items), `parse gives back what JSON.stringify wrote`, `parse gives empty for anything else` (`null`, `"{oops"`, `"[]"`, a repeated id, a name that is a number).

**Out of scope.** Components, saving, other fields.

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
