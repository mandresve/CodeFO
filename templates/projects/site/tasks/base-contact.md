# Task `base-contact`: how to reach us, and when

Size: small
Kind: ui
Effort: low
Depends on: base-catalog

**Context budget:** read `public/index.html`, `public/css/style.css` and `tests/test_site.py`, once each.

**Rule.** `public/contact.html`, a copy of `index.html` with the title `Contact · @NAME@` and the `h1` `Contact`, linked as `Contact` in the `nav` of every page, last.

**Strings / UI.** `Write to us:` and a link `hello@example.com` (`mailto:hello@example.com`). Then an `h2` `Opening hours` and a table with a `caption` `Opening hours` hidden by a class `visually-hidden`, the headers `Day` and `Hours`
(`th` with `scope="col"`), and the rows `Monday to Friday` / `9:00 to 17:00`, `Saturday` / `10:00 to 14:00`, `Sunday` / `Closed` (the day is a `th` with `scope="row"`).

**Code.** In `style.css`: the class `visually-hidden`, and a table that uses `--space` and a line of `--muted` between rows.

**Tests.** In `tests/test_site.py`: `test_contact_has_a_mail_link`, `test_the_table_has_headers` (five `th`, each with a `scope`), `test_every_page_links_to_contact`.

**Out of scope.** A form, a map, real data.

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
