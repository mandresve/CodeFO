# Task `tpl-site`: a project template for static web sites

Size: medium
Kind: code

**Context budget:** read `docs/TEMPLATES.md`, then every file under `templates/projects/cli/` (about 270 lines), once each. Do not read
`bin/cfo` nor `tests/`. The pattern to copy is `templates/projects/cli/`: same files, same style, same level of detail.

**Data that is the same in every template.** Files say `@NAME@` (the project), `@SLUG@` (the same in small letters with `-`), `@ITEM@` (one
word, the thing it keeps). `@ABOUT@` only in `README.md`. Never write a plural of `@ITEM@`. `QUESTIONS` is the line of `cli`, unchanged.
Nothing may depend on one server or system: it has to run on macOS and on any Linux, with only what `NEEDS` lists.

`docs/DESIGN.md` and the rules for screens come from the shared part `ui` (`templates/parts/ui/`): do not repeat them.

**Rule.** `cfo init --template site` gives a web site of plain HTML, CSS and JavaScript, without a build, that any host can serve, and tests that read
its pages. `@ABOUT@` cannot go into HTML: write `Write here what @NAME@ offers.` instead.

`README.md` starts with `# @NAME@` and `@ABOUT@`, as in the pattern: CodeFO puts its header, badges and footer. `BADGES='...'` in `template.conf` names the main libraries that
`NEEDS` does not have, such as `FastAPI, SQLite 3`; no badge for Python, C++ or CMake versions already in `NEEDS`.

**Files**, all in `templates/projects/site/`:
- `template.conf`: `TITLE='Web site: plain HTML, CSS and JavaScript, no build'`, `TEST='python3 -m unittest discover -s tests -q'`, `NEEDS='python3 3.6'`, `INCLUDE='ui'`, `TOOLS='frontend-design'`.
- `files/public/index.html`: `lang="en"`, charset, viewport, `<title>@NAME@</title>`, a meta description, a link that skips to `#main`, `header` with a `nav` (one link, `index.html`),
  `main id="main"` with one `h1`, `footer`; `css/style.css` and `js/main.js` (`defer`). Links are relative, so it also works in a subfolder.
- `files/public/css/style.css`: about 50 lines: custom properties for colours, space and width; light and dark with `prefers-color-scheme`; the system's font; visible
  `:focus-visible`; no movement with `prefers-reduced-motion`. Text and background with a contrast of at least 4.5 in both.
- `files/public/js/main.js`: marks the `nav` link of the current page with `aria-current="page"`; the site works without it.
- `files/tests/test_site.py`: standard library (`html.parser`, `unittest`), every `.html` under `public/`: `test_every_page_has_title_language_and_description`,
  `test_every_page_has_one_h1`, `test_local_links_and_files_exist` (`href` and `src`, also `#ids`; skips `http:`, `https:`, `mailto:`, `tel:`), `test_every_image_has_alt`,
  `test_ids_are_unique`. Messages name the page.
- `files/README.md`: `python3 -m http.server -d public`, the tests, and that `public/` is what gets published.
- `agents.md`: the lines of `cli`, for this layout: pages in `public/`, one stylesheet, colours only as custom properties, no frameworks nor files from other servers,
  the header and footer are the same in each page. It has a `Tests: ` item with the command and one test:
  `python3 -m unittest tests.test_site.SiteTest.test_every_page_has_one_h1`.

**First tasks** in `tasks/`, each with every section of the `cli` ones, all values, texts and test names written out:
- `base-catalog` (medium, ui): `public/catalog.html`, linked in the `nav` of every page, which shows each `@ITEM@` in `public/data/items.json` (`name`, `text`, optional `image` and `alt`) as a
  card, by `public/js/catalog.js` with `textContent` (never `innerHTML`); messages while it loads, when it is empty and when it fails; three example entries; a test of the shape of the JSON.
- `base-contact` (small, ui): `public/contact.html`, linked in the `nav` of every page: a `mailto:` link to `hello@example.com` and opening hours in a table with headers; no form.
- `base-publish` (small, code): `public/404.html` and `public/robots.txt`; tests that both exist and that no page over 100 KB nor image over 500 KB is published.

**Tests.** The gate runs `tests/test_templates.sh`, which makes a project from every template and runs its tests. While you work:
`CFO_TEST_NETWORK=1 sh tests/test_templates.sh site`. It must end with 0 failed and must not say "not run: the tests of site".

**Out of scope.** Every file outside `templates/projects/site/`. More dependencies, linters, Docker, CI files.

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
