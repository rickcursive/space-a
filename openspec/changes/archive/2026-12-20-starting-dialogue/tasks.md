# Tasks

## 1. Dialogue state and logic in Elm

- [x] 1.1 Add a `Dialogue` record (`lines`, `line`, `elapsed`) and a `dialogue : Maybe Dialogue` field on `Model`; add `initialDialogue : Dialogue` with the 2-3 station-radio lines (goal + queue/submit controls), each line ≤ 28 characters; verify with `devenv test` that the project still compiles and existing tests pass
- [x] 1.2 Set `dialogue = Just initialDialogue` in `startRun` (keeping `init` dialogue-free for existing tests) and verify a test that `startRun seed initialModel` has an active dialogue while `init seed` has none
- [x] 1.3 Add a derived revealed-character count from `elapsed` and a `charMs` reveal rate; advance `elapsed` for the active dialogue in `stepFrame`; add tests that revealed count grows with elapsed frame time, clamps at line length, and is deterministic for the same elapsed time
- [x] 1.4 Add a `DialogueAdvance` message: completes the current line if still revealing, advances to the next line, or clears the dialogue on the last line; add tests for complete-then-advance, advance-to-next-line and final-tap-closes
- [x] 1.5 Gate game input while `dialogue /= Nothing`: ignore HUD/menu/tile/submit messages in `updateGame` and keep `exec` from starting; add tests that HUD actions, tile taps/hovers and submit do not change state during the dialogue, and work again after it ends

## 2. Drawing the dialogue box in the HUD

- [x] 2.1 Extend `DrawView` with an optional dialogue payload (`lines` or current line, revealed count, line index, complete/prompt state) and set `animating = executing || pan /= Nothing || dialogueRevealing`; add a test that `drawView` reports the dialogue and `animating` while revealing
- [x] 2.2 Add the punctuation glyphs (`. , ! ? : '`) to the bitmap `font` in `src/port.js`
- [x] 2.3 Draw the dialogue box in the HUD bar when the dialogue payload is present: current line with only the revealed characters drawn, a prompt indicator when the line is complete, in the existing pixel font and bar height, hiding the normal HUD controls; verify visually in the dev server in wide and narrow layouts
- [x] 2.4 Make the prompt blink while a completed line waits for input, driven by the frame clock so the frame loop keeps running; verify the prompt blinks on the dev server and stops when the dialogue ends

## 3. Pointer input for dialogue

- [x] 3.1 Add a `dialogueTap` port (or equivalent) in `src/Main.elm` and `src/port.js`, and route a canvas click to it whenever a dialogue is active, before screen/menu/HUD/tile routing; verify clicking anywhere on the canvas advances the dialogue and generates no HUD/tile action
- [x] 3.2 Verify hover over the world does not highlight tiles while the dialogue is active

## 4. Game flow and tests

- [x] 4.1 Ensure `START` and `PLAY AGAIN` both open the dialogue on the new run and that the title/help/result screens show no dialogue; add game-flow tests covering start and play-again replay
- [x] 4.2 Run `devenv test` and `devenv shell --no-tui -- build` and verify all tests and the build pass

## Workflow follow-up

- Archive the change after review, committing code, synced specs and the archived change together.
