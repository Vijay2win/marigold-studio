# Shanvi's Studio 🎨

A gentle, joyful iPad app made for Shanvi (5th grade): artistic, understands
everything, speaks in words, and is learning to speak in full sentences.
The app keeps her happily busy with things she already loves, and quietly
triggers thinking and sentence-building along the way.

Design rules everywhere: **no timers, no losing, no buzzers.** Every screen
can be repeated as many times as she likes. Everything speaks out loud
(with a slow-voice option), help is always one tap away, and everything she
makes is saved on the iPad.

## The rooms

- **🎨 Art Studio** — Finger or Apple Pencil painting (PencilKit) with
  marker / pencil / crayon / eraser, 12 colors + any color, brush size,
  undo/redo. Nine coloring templates (mandala, butterfly, stained glass,
  ocean waves, mountain sunset, cozy cat, space planets, pattern quilt,
  blank canvas) with light guide lines, plus a rotating painting idea she
  can hear read aloud. Saving asks her to name the painting and write one
  sentence about it (with sentence starters) — art and language together.
- **🧩 Crossword Corner** — 10 themed puzzles (art, animals, nature,
  kitchen, school, space, ocean, music, home, seasons). She is good at
  spelling and needs help *finding* words, so every clue has: an emoji, a
  spoken clue, an easy hint, and a **word bank** to choose from, plus
  "show a letter" and a kind check that highlights only the letters to
  re-look at. Big on-screen keyboard, tap a cell to switch Across/Down.
- **💬 Word Studio** — three activities:
  - *Build a Sentence*: 12 scenes (painting, park, snack, rainy day,
    school, animals, beach, music, reading, dinner, weekend, night).
    Tap one choice per row (Who / Action / What) to build a full sentence,
    listen to it, listen slowly, say it out loud, save it to her book.
  - *Type the Word*: 60 words in 6 categories. Letter tiles turn green as
    she types correctly; hear the word, or hear it in a sentence.
  - *My Writing*: free writing with sentence starters and emoji stamps,
    read back aloud at normal or slow speed, saved to her book.
- **🔢 Math Meadow** — 5th-grade topics (add/subtract, multiply, divide,
  fractions, decimals & money, number patterns) at Warm-Up and 5th Grade
  levels. Big keypad, spoken problems, step-by-step hints revealed one at
  a time, and picture help (place-value blocks, partial products, equal
  groups, fraction bars, money breakdown, pattern jumps). After two tries
  she can see the answer with the steps — never stuck, never shamed.
- **🌈 Pattern Play** — color-by-number pixel art (10 pictures) for the
  repetitive, calming coloring she enjoys. Tap or drag, peek at the
  finished picture, progress bar, checkmarks as squares land right.
- **🖼️ My Gallery & Book** — all her saved paintings (with her sentence
  about each, read aloud) and all her saved sentences, listen / listen
  slowly. Stars earned across every room show on the home screen.

## Building

Requires Xcode 16+ and [XcodeGen](https://github.com/yonaskolb/XcodeGen)
(the project is described in `project.yml`):

```sh
brew install xcodegen
xcodegen generate
open ShanviStudio.xcodeproj
```

Then run on an iPad (iPadOS 17+) or the iPad simulator. Signing is
automatic; pick your team in Xcode if prompted. To put it on her iPad,
connect the iPad, select it as the run destination, and press Run
(a free Apple ID works; the app then needs re-running every 7 days,
a paid developer account lasts a year).

Run the unit tests with ⌘U. They verify every crossword grid is
consistent (crossings agree, word banks contain answers), every generated
math problem accepts its own answer and carries hints, sentence scenes
build their sample sentences, and progress persists.

## Notes

- All data stays on the device (`Documents/ShanviStudioData/`): progress,
  stars, saved sentences, and painting PNGs. No accounts, no network.
- Voice uses the system speech synthesizer; the home screen has
  **Slow voice** and **Sound on/off** toggles.
- Content lives in `ShanviStudio/Models/` as plain Swift data — adding a
  crossword, scene, word list, or pattern is just adding an entry there.
