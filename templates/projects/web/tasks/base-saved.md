# Task `base-saved`: a state that is still there after the page is closed

Size: small
Kind: code

**Context budget:** read `src/App.test.tsx`, once, for the style of a test. Nothing else is needed.

**Rule.** A reducer whose state is saved in `localStorage` after each change and read when the page opens. When the browser does not let it save
(private mode, full), the page goes on working and says so.

**Code.** A new file, `src/useSaved.ts`:
`export function useSaved<S, A>(key: string, reduce: (state: S, action: A) => S, parse: (text: string | null) => S): [S, (action: A) => void, boolean]`.
The third value is `true` when the last save failed. It is `useReducer` with `parse(localStorage.getItem(key))` as its first state (a `getItem` that throws
counts as `null`), and a `useEffect` that runs `localStorage.setItem(key, JSON.stringify(state))`.

**Tests.** `src/useSaved.test.ts`, with `renderHook` and `act` from `@testing-library/react`, a counter as reducer, and `localStorage.clear()` before each:
`starts with what parse makes of nothing`, `saves each change`, `a new page starts with what was saved`,
`a browser that cannot save says so and goes on` (`vi.spyOn(Storage.prototype, "setItem")` that throws), `a browser that cannot read starts from nothing`.

**Out of scope.** Several tabs at once, a server, using it in `src/App.tsx` (task `base-screen`).

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
