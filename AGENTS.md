# AGENTS.md

Guidance for AI coding agents (and humans) working on this repository.
Keep personal information out of this file, the README, commit messages,
and code comments: describe the learner generically ("the learner",
"a young student"), never by name, age, school, health, or family details.
In-app display strings are product copy and are out of scope for this rule.

## What this is

A SwiftUI iPad app (iPadOS 17+, Swift 5.9, XcodeGen project) bundling
ten calm learning "rooms": Art Studio, Crossword Corner, Word Studio,
Listen & Type, Math Meadow, Pattern Play, Story Corner, Brain Games,
Trace & Write,
and My Gallery & Book. It is a single app target plus a unit-test target.
There is no backend, no account system, and no network use; all data is
stored on-device.

## Design rules (do not break these)

1. **No timers, no losing, no buzzers, no streaks that can be lost.**
   Wrong answers get kind, specific feedback and another try.
2. **Help is always one tap away**: hints, word banks, picture help,
   reveal-a-letter, reveal-the-answer after two tries. The learner must
   never be stuck with no way forward.
3. **Everything is speakable.** Any word, clue, sentence, or problem the
   learner is expected to read must have a listen button (normal and,
   where it matters, slow). Use `SpeechService` via `@EnvironmentObject`;
   respect its mute and slow-mode toggles. Never call
   `AVSpeechSynthesizer` directly from a view.
4. **Repetition is a feature.** Activities must be replayable endlessly
   without penalty; stars are only ever added, never removed, and
   re-completing finished content awards no duplicate stars.
5. **Big targets, big type.** Minimum tap target ~44pt, body text at
   least `.headline` rounded, primary content `.title` or larger.
   Use the palette and components in `App/AppTheme.swift` and
   `Views/SharedComponents.swift` (`studioCard`, `ChoiceChip`,
   `SpeakButton`, `CelebrationOverlay`, pill/soft button styles).
6. **Celebrate completions** with `CelebrationOverlay` and a spoken
   message. Keep animations gentle (no fast flashing or shaking).

## Architecture

- `MarigoldStudio/App/` — app entry point and theme.
- `MarigoldStudio/Models/` — all content as plain Swift data plus pure
  logic (crossword grids, math generation, libraries). No SwiftUI
  imports here except where a model genuinely carries a `Color`
  (`PatternModels`). Content additions belong here, not in views.
- `MarigoldStudio/Services/` — `SpeechService` (text-to-speech) and
  `PersistenceService` (JSON progress + artwork PNGs in Documents).
- `MarigoldStudio/Views/` — one file per room, plus `HomeView` (room
  registry: `StudioRoom` enum drives the home grid and navigation) and
  `SharedComponents`. Adding a room means: a view file, a `StudioRoom`
  case with title/subtitle/emoji/accent, and a `roomView` branch.
- `AppState` (`@MainActor ObservableObject`) owns stars, completions,
  saved sentences, and saved artworks, and persists on every change.
  Views read it via `@EnvironmentObject`; they never write files directly.
- The Xcode project is generated from `project.yml` with XcodeGen.
  **Never edit or commit the `.xcodeproj`** (it is gitignored). New
  source files under `MarigoldStudio/` or `MarigoldStudioTests/` are picked
  up automatically on the next `xcodegen generate`.

## Content conventions

- **Crosswords** (`CrosswordModels.swift`): 6 clues per puzzle, grid at
  most 10 rows × 11 cols. Every clue needs an emoji, a plain-language
  clue, an `easyHint`, and a 4-word `wordBank` that **contains the
  answer** (that is the main word-finding help). Crossing letters must
  agree; answers must fit inside the grid. Clue ids are
  `<prefix>_<number><a|d>`; numbers follow standard crossword numbering
  by start cell. Validate with the unit tests before committing.
- **Sentence scenes** (`WordModels.swift`): 3 slots × 4 options. The
  `sampleSentence` must be buildable from the slot options (each slot
  contributes one option that appears verbatim in the sample), because
  the builder opens on the sample so the learner always sees a complete,
  correct sentence first. Options in the last slot end with a period.
- **Practice words**: uppercase `word`, an emoji, and a `sentence` that
  contains the word (case-insensitive). Keep vocabulary concrete and
  pictureable; prefer words tied to art, nature, food, animals, school.
- **Math** (`MathModels.swift`): every generated problem must accept its
  own `correctAnswerDisplay` via `isCorrect`, carry 2–3 `stepHints`
  (last hint states the answer), a `spokenPrompt` that reads naturally
  aloud, and a `visualAid`. New topics need: a `MathTopic` case
  (title/shortTitle/emoji/inputMode), a generator function, a
  `MathVisualAid` case if existing aids don't fit, and rendering for it
  in `MathVisualAidView`. Warm-Up level stays gentle (small numbers,
  no negative results); Grade-5 level is the stretch.
- **Pixel patterns** (`PatternModels.swift`): 8×8 grids of `PixelColor`
  raw values (0 = empty). The picture must be recognizable from the
  filled cells alone.
- **Stories** (`StoryModels.swift`): 12 sentences and 4 comprehension
  questions per story, each question with 3 choices and a correct
  index, answerable from the story text. Sentences are read aloud
  individually, so each must stand alone.
- **Coloring pages** (`ColoringCatalog.swift`): 135 pages. Classics
  are hand-drawn `ColoringTemplate` outlines; the rest are detailed
  scenes composed by `SceneOutlineView` from a seed. Scene style is
  strict: few elements, big shapes, smooth curves, thick rounded
  strokes, closed regions to color inside. The first detailed version
  read as confusing clutter; if a scene looks busy, simplify it. Add pages by adding titles to a
  category list; add a new scene kind only with a matching `Scene`
  drawing function. Do not add downloaded artwork without a clear
  license; generated outlines avoid the problem entirely. Switching
  pages with paint on the canvas must always ask save/clear/keep.

## Validation before committing

There may be no Xcode in your environment. At minimum:

1. Parse every Swift file (e.g. a Swift grammar parser) — no syntax errors.
2. Re-check content invariants the unit tests assert: crossword
   crossings/word banks, scene samples buildable, practice words appear
   in their sentences, pixel grids are 8×8 with valid color values,
   story questions have a valid correct index.
3. If Xcode is available: `xcodegen generate`, build for an iPad
   simulator, and run the unit tests (⌘U). Say plainly in your summary
   whether a real compile happened or only the checks above.
4. Update the README room/content counts when content volume changes.
5. Icon changes go through `design/generate_icon.py` (bold single
   shape, no text, check legibility at 60px), never a hand-edited PNG.

## Commits

- Small, descriptive commits; summarize content counts when they change
  (e.g. "crosswords 10 → 20").
- Do not commit generated projects, DerivedData, or user data.
- Push only when asked, unless the task explicitly includes publishing.
