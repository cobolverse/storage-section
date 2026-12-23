# AGENTS.md

A music video that COBOL draws in the browser. `README.md` says what each program does.

| Path | What |
|---|---|
| `cob/` | the video: every program and the one copybook, `SHOT` |
| `site/` | the page: `app.js` plays, edits and draws; `cpu.js` runs DIRECTOR and LYRICS; `cut.js` makes the links |
| `vendor/cobgl/` | cobgl's `src/`, unchanged, at `COMMIT` |
| `test/`, `site/check.mjs` | the checks CI runs (commands in the README) |

Rules:

- If a picture can be computed in COBOL, compute it in COBOL. The page only passes numbers.
- A scene writes three plates, `INK-1`, `INK-2` and `INK-K`, from 0 to 1. Colour belongs to DIRECTOR, dots and words to PRESS.
- Everything follows the song: use `BAR-AT`, `BEAT-AT`, `KICK` and `CLOCK`, so that a seek gives the same picture.
- Compose for 3 by 2 up to 16 by 9. No fast full-screen flashing.
- A number worth playing with goes in WORKING-STORAGE with a `VALUE` and an 88 `THRU` range: that makes it a slider.
- Every program has to compile in GnuCOBOL as well. Fixed format, columns 8 to 72.
- Don't edit `vendor/`; fix cobgl and copy it again.
- The song and the lyrics are not under the MIT license.
