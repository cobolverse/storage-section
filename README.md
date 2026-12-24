# Storage Section

A music video about COBOL data storage, drawn by COBOL.

**Watch it: [cobolverse.github.io/storage-section](https://cobolverse.github.io/storage-section/)**

![The title: STORAGE SECTION over a tape drive, printed in blue and orange dots](site/card.jpg)

There is no video file. The page plays the song and runs twelve COBOL programs, most of them on your graphics card, once for
every pixel of every frame. [cobgl](https://github.com/cobolverse/cobgl) compiles them as the page loads, and again whenever you
change one: the code is next to the picture, and an edit is on the air a moment later. If it doesn't compile, you get the line
number and the last version that worked keeps playing.

| Program | |
|---|---|
| [`TAPE`](cob/TAPE.cbl) | the intro |
| [`TOWER`](cob/TOWER.cbl) | WORKING-STORAGE: every window is a byte that stays on, because the GPU really keeps the item between frames |
| [`RECORD`](cob/RECORD.cbl) | the hook, three times, with the spectrum of the sound around the record |
| [`FRAMES`](cob/FRAMES.cbl) | IS INITIAL starts over each bar, then IS RECURSIVE opens frames inside frames |
| [`TRACKS`](cob/TRACKS.cbl) | EXTERNAL is one slab across every track, THREAD-LOCAL a track for each thread |
| [`SWEEP`](cob/SWEEP.cbl) | INITIALIZE wipes a dump and skips the FILLER |
| [`BORROW`](cob/BORROW.cbl) | LINKAGE owns nothing |
| [`CHADS`](cob/CHADS.cbl), [`CHAD`](cob/CHAD.cbl) | the confetti: a vertex program and the pixels it hands over |
| [`PRESS`](cob/PRESS.cbl) | prints it all: a screen of dots for each ink, slightly out of line, and the words |
| [`DIRECTOR`](cob/DIRECTOR.cbl) | follows the beat, cuts between scenes, picks the inks |
| [`LYRICS`](cob/LYRICS.cbl) | the words and the bar each line starts on |

## Things to try

- Turn the sliders under the picture. Each one is a `VALUE` in WORKING-STORAGE, and an 88 with `THRU` gives its range.
- Set `DOTS` to 30 or `GHOST` to 0.95 in `PRESS`.
- Move a `WHEN` in `DIRECTOR` and you have moved a cut. The strip under the picture moves with it.
- "Copy a link to my version" puts your COBOL in the link, so whoever opens it sees your cut.
- Are the words early or late? Open `LYRICS`, press "Time the words by tapping", play the song and press T as each line starts.

## Work on it

```sh
python3 site/build.py --out _site && python3 -m http.server -d _site   # see it
node test/compare.mjs                                                  # needs GnuCOBOL 3
node test/pace.mjs                                                     # a slow screen is not a slow card
npm install --no-save playwright-core@1 && node site/check.mjs _site   # needs Chrome
```

`compare.mjs` has GnuCOBOL compile every program, then runs DIRECTOR and LYRICS in GnuCOBOL and in cobgl through the whole song
and checks that they agree. `check.mjs` plays, edits, breaks, retimes and shares the video in Chrome.

`vendor/cobgl` is an unchanged copy of cobgl's `src/` at the commit in [`COMMIT`](vendor/cobgl/COMMIT). Fix it there.

## The song

"Storage Section" is by [iladin](https://suno.com/song/79c5ba96-9379-4190-9d80-ec8716691a3d), made with Suno. The song and its
words are here for non-commercial use with this video and are not covered by the [MIT license](LICENSE), which is for the rest.
