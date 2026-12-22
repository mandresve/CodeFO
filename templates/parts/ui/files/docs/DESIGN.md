# How @NAME@ looks and behaves

The captain fills this in once, with the user, before the first screen. The crew builds every screen from it, so that they all look like one
product and nobody decides a colour twice. The values live in the code in one place; this says what they are for.

**In one sentence.** <!-- The feeling and why it suits who uses it: "calm and exact, like a good instrument", not "modern and clean". -->

| Role | Light | Dark | For |
|---|---|---|---|
| background, surface | | | |
| text, quiet text | | | contrast of at least 4.5 with what is behind |
| accent | | | the one main action of each screen, nothing else |
| good, warning, danger | | | always with a word or an icon, never the colour alone |

- **Type.** Families, and a scale of at most five sizes. Numbers that change have digits of the same width.
- **Space.** One unit and its multiples. Corners, lines and shadows: one value each.
- **Movement.** What moves, how long (under 200 ms), and nothing for who asks for less movement.
- **The detail that makes it ours.** One.

## Every screen

- Says what it is and has one main action. The most important number or thing is the largest.
- Has its five states: empty (and what to do), loading, with data, with too much data, and with an error (what happened and how to go on).
- Works with the keyboard alone, with the focus visible, at 200 % of the text size and in the smallest window it allows.
- Names each control. Asks before what cannot be undone, and only then.

## Hardware and measures, when there are

- A value has its unit, its age and whether it can be trusted: a frozen reading never looks alive.
- What is commanded and what is measured are told apart. Stop is always in sight, works at once and never asks.
