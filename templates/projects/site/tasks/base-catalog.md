# Task `base-catalog`: a page that shows each @ITEM@

Size: medium
Kind: ui

**Context budget:** read `public/index.html`, `public/css/style.css`, `public/js/main.js` and `tests/test_site.py`, once each.

**Rule.** `public/catalog.html` shows each @ITEM@ of `public/data/items.json` as a card, in the order of the file.

**Data.** `items.json` is a list of `{"name": "First", "text": "One sentence.", "image": "images/first.jpg", "alt": "What the image shows"}`. `name` and `text` are required and not empty;
`image` and `alt` go together or not at all. Write three examples, without images: `First`, `Second`, `Third`.

**Code.**
- `public/catalog.html`: a copy of `index.html` with the title `Catalog · @NAME@`, one `h1` `Catalog`, `<p id="status" role="status">Loading…</p>` and `<ul id="items" class="cards"></ul>`; `js/catalog.js` with `defer`.
- `public/js/catalog.js`: `fetch("data/items.json")`; a response that is not `ok` is a failure. Each card is an `li` with an `h2`, a `p` and, if it has one, an `img` with `alt`, `loading="lazy"`. Only `textContent` and `createElement`.
- `public/css/style.css`: `.cards` is a grid of `repeat(auto-fill, minmax(16rem, 1fr))`, without bullets, the cards on `--surface`.
- The link `Catalog` in the `nav` of every page.

**Strings / UI.** `Loading…` at first, then nothing; `There is nothing here yet.` for an empty list; `This could not be loaded. Try again later.` when it fails.

**Tests.** In `tests/test_site.py`: `test_items_have_the_right_shape` (a list; the required texts; `image` and `alt` together; each image exists), `test_every_page_links_to_the_catalog`.

**Out of scope.** Filters, a page for each @ITEM@, real images.

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
