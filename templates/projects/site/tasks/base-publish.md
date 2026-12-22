# Task `base-publish`: ready for a host, and light

Size: small
Kind: code
Effort: low

**Context budget:** read `public/index.html` and `tests/test_site.py`, once each.

**Rule.** Hosts show `404.html` for a page that does not exist, at any depth, so its links cannot be relative to the page that was asked for.

**Code.**
- `public/404.html`: a copy of `index.html` with the title `Not found · @NAME@`, the `h1` `This page does not exist` and the paragraph `Go to the start page.` with a link to `index.html`. Its styles go inside it, in a `<style>` of at most 10 lines,
  because the stylesheet may not be found from there.
- `public/robots.txt`: `User-agent: *`, then `Allow: /`.

**Tests.** In `tests/test_site.py`: `test_the_404_page_and_robots_exist`, `test_nothing_is_too_heavy` (no page over 100 KB, no image over 500 KB; the message names the file and its size).

**Out of scope.** Choosing a host, a sitemap, analytics.

Done when the gate ends with `GATE: PASS`, the branch is pushed and the report is written.
