# Marigold Studio 🌼

A gentle, joyful iPad learning app that bundles several mini-apps into one
calm "studio" with ten rooms: painting, crosswords, sentence building,
listen-and-type dictation, typing, math, pattern coloring, read-along
stories, brain games, and letter tracing.

Design rules everywhere: **no timers, no losing, no buzzers.** Every
activity can be repeated as many times as the learner likes. Everything
can be heard read aloud (with a slow-voice option), help is always one
tap away, and everything created is saved on the device.

## The rooms

- **🎨 Art Studio** — Finger or Apple Pencil painting (PencilKit) with
  marker / pencil / crayon / eraser, a color palette plus a full color
  picker, brush size, and undo/redo, all in one slim icon toolbar so
  the canvas owns the screen. **136 coloring pages** in a thumbnail
  picker with categories (Classics, Landscapes, Gardens, Ocean,
  Animals, City & Home, Space, Patterns, Food): detailed scenes with houses,
  trees, mountains, rivers, fences and flowers, plus mandalas and
  quilts. Switching pictures with paint on the canvas asks first:
  save it, clear it, or keep coloring. Plus 36 rotating painting
  ideas that can be heard read aloud. Saving asks for a title and one sentence
  about the picture, with sentence starters provided.
- **🧩 Crossword Corner** — 40 themed puzzles (art, animals, nature,
  kitchen, school, space, ocean, music, home, seasons, garden, sports,
  body, travel, farm, sea life, feelings, and more), 6 words each.
  Every clue has an emoji, a spoken clue, an easy hint, and a **word
  bank** to choose from, plus "show a letter" and a kind check that
  highlights only the letters to re-look at. Big on-screen keyboard;
  tap a cell to switch Across/Down.
- **💬 Word Studio** — three activities:
  - *Build a Sentence*: 24 scenes. Tap one choice per row
    (Who / Action / What) to build a full sentence, listen to it,
    listen slowly, say it out loud, and save it to the book.
  - *Type the Word*: 120 words in 12 categories. Letter tiles turn
    green as each correct letter is typed; hear the word, or hear it
    used in a sentence.
  - *My Writing*: free writing with sentence starters and emoji
    stamps, read back aloud at normal or slow speed, saved to the book.
- **🎧 Listen & Type** — its own room, separate from tracing and
  Word Studio. The app speaks a sentence, the learner types it from
  hearing on the iPad keyboard. Hundreds of thousands of generated
  sentences across five complexity levels, starting mid-level and
  leveling up automatically, word-by-word feedback, typo help with
  word splitting (but-ter-fly), spoken congratulations, then the
  next sentence automatically.
- **🔢 Math Meadow** — 9 topics (add/subtract, multiply, divide,
  fractions, decimals & money, number patterns, story problems, telling
  time, shapes) at Warm-Up and Grade-5 levels. Big keypad, spoken
  problems, step-by-step hints revealed one at a time, and picture help
  (place-value blocks, partial products, equal groups, fraction bars,
  money breakdown, pattern jumps, an analog clock face, polygon
  outlines). After two tries the answer can be revealed with the steps,
  so the learner never gets stuck.
- **🌈 Pattern Play** — color-by-number pixel art, 20 pictures.
  Tap or drag to paint, peek at the finished picture, progress bar,
  checkmarks as squares land right.
- **📖 Story Corner** — 12 read-along stories, 12 sentences each.
  Tap any sentence to hear it, hear the whole story (normal or slow),
  then answer four gentle comprehension questions, one at a time.
- **🧠 Brain Games** — Memory Match (4 themes) and a Sorting Game
  (4 sorting sets: food/animal, sky/sea, big/small, warm/cool colors).
  Unlimited tries, everything spoken.
- **✍️ Trace & Write** — trace letters, numbers 0–20, 40 words, and
  36 full sentences, in print or **cursive** (Snell Roundhand guide),
  over handwriting guide lines with finger or Apple Pencil.
- **🖼️ My Gallery & Book** — all saved paintings (with the sentence
  written about each, read aloud) and all saved sentences.
  Stars earned across every room show on the home screen.

## Building

**New to Xcode? Start with [SETUP.md](SETUP.md)** — requirements
checklist, Xcode install, signing with a free Apple Account, iPad
Developer Mode, first deploy, and the free-account 7-day rule.
`scripts/setup-mac.sh` checks the Mac and opens the project for you.

Requires Xcode 16+ and [XcodeGen](https://github.com/yonaskolb/XcodeGen)
(the project is described in `project.yml`):

```sh
brew install xcodegen
xcodegen generate
open MarigoldStudio.xcodeproj
```

Then run on an iPad (iPadOS 17+) or the iPad simulator. Signing is
automatic; pick a development team in Xcode if prompted. To install on
a personal iPad, connect it, select it as the run destination, and press
Run (a free Apple ID works, with the app needing a re-run every 7 days;
a paid developer account lasts a year).

Run the unit tests with ⌘U. They verify every crossword grid is
consistent (crossings agree, word banks contain answers), every
generated math problem accepts its own answer and carries hints,
sentence scenes build their sample sentences, stories are well-formed,
and progress persists.

## Notes

- All data stays on the device (Documents folder): progress, stars,
  saved sentences, and painting PNGs. No accounts, no network.
- Voice uses the system speech synthesizer and automatically picks
  the most natural installed English voice (Premium Ava/Zoe when
  downloaded; see SETUP.md). Sound, slow voice, and voice status live
  behind the single **Settings** gear on the home screen and are
  remembered between launches. Tapping a speaker button while it is
  talking stops it.
- First launch shows a one-time welcome card; every room has a big
  **Home** button so getting back is never a hunt.
- The app icon is generated by `design/generate_icon.py` (Pillow);
  rerun it after any icon design change.
- Content lives in `MarigoldStudio/Models/` as plain Swift data. Adding a
  crossword, scene, word list, story, or pattern is just adding an
  entry there; see `AGENTS.md` for the conventions and validation rules.
