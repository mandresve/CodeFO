---
name: interface
description: Design, build or review any screen of this project (web page, desktop window, control panel, game menu) so that it is beautiful, usable and consistent at a low cost in tokens. Use before writing or changing anything a person sees.
---

# Interfaces in this project

Design costs judgement once; screens are then mechanical. So the captain decides and the crew builds.

1. **Direction, once.** If `docs/DESIGN.md` is empty: load the `frontend-design` skill when it is installed (`cfo tools` adds it) and any other design skill the user has.
   Look at the brief and who uses it. Propose one direction in a few lines, not three. With the user's yes, fill in `docs/DESIGN.md` and put its values
   in the one place of the code (CSS custom properties, the Qt palette, Avalonia resources, constants of the game).
2. **One screen by hand.** The captain makes the first real screen, with its five states, until it is right. It is the pattern.
3. **The rest, by the crew.** Specs of kind `ui` that name that screen as the pattern, the exact texts, the five states and the keyboard. No spec
   leaves a colour, a size or a wording open.
4. **Look at it once.** Run it, take one screenshot in light and one in dark at the size people use, and look. Fix everything seen in one go. Do not take a
   screenshot after each change: an image costs more than the diff.
5. **Review** against "Every screen" in `docs/DESIGN.md`. A value that is not one of the design's is a mistake, however good it looks.

Looks that nobody chose are mistakes too: a purple gradient, cards inside cards, everything centred, an emoji as an icon, a shadow on everything.
