# Task `base-screen`: the first screen, to add, mark and remove

Size: medium
Kind: ui
Depends on: base-store base-saved

**Context budget:** read `src/App.tsx`, `src/App.test.tsx`, `src/store.ts`, `src/useSaved.ts` and `src/style.css`, once each.

**Rule.** Under the title, a form with one field and a button; under it, the list, oldest first. Each row has a checkbox with its name as the label, and
a button that removes it. Enter in the field adds. After adding, the field is empty and keeps the focus; a name that is only spaces does nothing.

**Code.** `src/ItemForm.tsx` (`{ onAdd: (name: string) => void }`), `src/ItemList.tsx` (`{ items: Item[]; onToggle: (id: number) => void; onRemove: (id: number) => void }`), and
`src/App.tsx`, which joins them with `useSaved("@SLUG@", reduce, parse)`. In `src/style.css`: rows with the name on the left and the button on the right; a done name is struck through.

**Strings / UI.** The field's label: `New @ITEM@` (also its `maxLength={200}`). Buttons: `Add`, and `Remove` with `aria-label={"Remove " + name}`. With an empty list: `Nothing yet.` When it
cannot save, a `role="alert"`: `This browser is not saving your changes.`

**Tests.** `src/App.test.tsx`, with `fireEvent` and `localStorage.clear()` before each, and the test that is there stays: `adds with the button and empties the field`,
`spaces add nothing`, `marks one as done`, `removes one`, `says when there is nothing`, `is still there on a new page` (unmount, render again), `says when it cannot save`.

**Out of scope.** Changes to `src/store.ts` and `src/useSaved.ts`, routes, editing a name, other libraries.

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
