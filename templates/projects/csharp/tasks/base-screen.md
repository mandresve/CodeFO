# Task `base-screen`: the first screen, to add, mark and remove

Size: medium
Kind: ui
Depends on: base-store base-settings

**Context budget:** read every file of `src/App/`, the signatures in `src/Core/Store.cs`, `tests/WindowTests.cs` and `docs/DESIGN.md`, once each.

**Rule.** Under the title, a text box and a button; under them the list, oldest first. Each row has a check box with the name and a button that removes it. Enter in the text box adds. After
adding, it is empty and keeps the focus. The button is off while the name is empty or only spaces.

**Code.** `src/App/MainViewModel.cs`: the constructor takes the `Store`; `NewName`, `ObservableCollection<ItemViewModel> Items`, `bool IsEmpty`, `string? Problem`; the commands `LoadAsync`, `AddAsync` (with `CanExecute`) and
`RemoveAsync(ItemViewModel)`; marking a row saves it. A `StoreException` puts its message in `Problem`, and the next thing that goes well takes it away. `src/App/ItemViewModel.cs`: one row. `Application.axaml.cs` makes
the store at `store.json` in `Settings.DataFolder()`, and loads when the window opens. The list is a `ListBox` that only draws the rows in sight. New sizes go to `Design.axaml`.

**Strings / UI.** Watermark and accessible name of the text box: `New @ITEM@` (`MaxLength` 200). Buttons: `Add`, and `Remove` with the accessible name `Remove ` and the name. Empty list: `Nothing yet.` `Problem` is shown over the list.

**Tests.** `tests/MainViewModelTests.cs` with a store in a temporary folder: `Adding_shows_it_and_empties_the_name`, `Spaces_cannot_be_added`, `Marking_is_kept_for_a_new_window`, `Removing_takes_it_out`,
`A_broken_file_is_said_and_the_window_goes_on`. In `tests/WindowTests.cs`, with `[AvaloniaFact]`: `Enter_adds` (`window.KeyTextInput`, `window.KeyPressQwerty`), `An_empty_list_says_so`.

**Out of scope.** Changes to `src/Core`, editing a name, menus, other windows.

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
