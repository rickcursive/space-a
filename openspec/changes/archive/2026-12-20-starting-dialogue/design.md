# Design

## Context

See proposal.md - Why. Constraints from the current code:

- `src/Main.elm` is the whole game logic: `Model`, `Screen` (`Title`, `Help`, `Playing`, `Result`), `exec` phases timed by `stepFrame` on the `frame` port, and `drawView` which builds the `DrawView` payload sent to JS.
- `src/port.js` draws everything: `hudLayout` lays out the 48px (wide) / 88px (narrow) bottom HUD bar, `drawText` renders a 5x7 bitmap `font` with 6px advance and 9px line height. The `font` only has A-Z, 0-9, space and `-`.
- The canvas schedules `requestAnimationFrame` only while `view.animating` is true (`port.js` `draw` subscriber), and `port.js` routes clicks: `lastScreen` buttons -> `lastMenu` -> `lastHud` buttons -> world tile tap.
- World input and HUD actions are gated in `updateGame` by `playing = model.screen == ScreenPlaying`.

## Goals / Non-Goals

**Goals:**
- A dialogue box that lives in the existing bottom HUD container and reuses its pixel font and bar height.
- Typewriter reveal timed by the existing frame clock in Elm, so it is deterministic and unit-testable without the browser.
- Tap-to-advance (complete line, then next line), replay on every new run, full input gating while active.

**Non-Goals:**
- No branching dialogue, choices, characters, portraits, audio or save state.
- No changes to the title screen, help panel or result screen.
- No new capabilities beyond the starting dialogue (no mid-game triggers).

## Decisions

- **Dialogue as a separate `Maybe Dialogue` field on `Model`**, not a new `Screen` value. It is active only during `ScreenPlaying` and renders inside the HUD bar; a `Screen` value would bypass the world/HUD draw path. `Dialogue = { lines : List String, line : Int, elapsed : Float }`; revealed character count is derived from `elapsed` (`floor (elapsed / charMs)` clamped to line length).
- **Reveal driven by `Frame` in `stepFrame`**, alongside existing pan/exec timers, and `drawView` sets `animating = executing || pan /= Nothing || model.dialogue /= Nothing` so frames keep arriving for reveal and prompt blink. Alternative considered: `Date.now()` in JS - rejected because it breaks deterministic tests and the "rules independent of the clock" requirement in canvas-hud.
- **Dialogue advance as a `DialogueTap` Msg** fed from a click anywhere on the canvas while `view.dialogue /= Nothing` through a dedicated `dialogueTap` port. In `port.js`, the click handler checks `lastView.dialogue` before `lastScreen`/`lastMenu`/`lastHud`/tile routing, and hover is suppressed while a dialogue is active.
- **Content authored as in-world prose lines in Elm** (prologue waking the player, then station-radio lines; no direct HUD control names). Lines are written naturally and word-wrapped at draw time in JS by `wrapText` to the logical width, with the rows centered in the HUD bar and a blinking prompt after the last row when a line is complete. This keeps the prose editable without hand-wrapping and still fits the narrow 88px bar.
- **Font glyphs added in `port.js`**: `. , ! ? : '` in the same 5x7 cells. `textWidth`/`drawText` already iterate per character; unknown glyphs are skipped today, so punctuation needs explicit entries.
- **Gating in Elm**: while `model.dialogue /= Nothing`, `updateGame` treats `playing` as false so `AddAction`, `RemoveAction`, `Submit`, `HoverTile`, `TapTile`, `MenuScan`, `MenuUndo`, `HudAction`, `MenuAction` are ignored; `Frame` still updates the dialogue timer. `drawView` hides `menu` while the dialogue is active, and `port.js` skips drawing the normal HUD controls when `view.dialogue` is present.
- **Replay on every run**: `startRun` sets `dialogue = Just initialDialogue`; `init` used directly by tests stays without dialogue so existing tests are unaffected, while `startRun`/`SeedReceived` path activates it. Tests that build a `Model` via `init` and want dialogue can set it explicitly or use a helper.
- **Idle frames skip redraws**: `isIdleFrame` compares the dialogue's visible state (revealed count, completion, prompt blink phase) so frames that do not change what is drawn do not trigger a `draw` command. `port.js` also only resizes the canvas backing store when its dimensions actually change, avoiding a full reallocation every animation frame.

## Risks / Trade-offs

- [Existing tests construct `init seed` and expect playing HUD immediately] → Only `startRun` (the real start path) opens the dialogue; `init` stays dialogue-free, and new tests cover the `startRun` path. If a test uses `startRun`, it must dismiss the dialogue first.
- [Line width on narrow (phone) windows] → `wrapText` wraps each line to the available logical width and centers the rows; the prompt is clamped inside the bar; verify narrow layout.
- [Tap vs hover on touch devices] → A tap on a revealing line completes it rather than advancing; no double-advance from one tap.
- [Animation not running when the game is otherwise idle] → `animating` is true while a dialogue exists, so the frame loop keeps running for reveal and the prompt blink; idle frames that change nothing visible skip the redraw.
