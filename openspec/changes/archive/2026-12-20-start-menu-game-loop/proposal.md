# Proposal

## Why

The game drops straight into a fixed world (seed 42) on page load, and reaching the station or running out of fuel/oxygen only paints a `DOCKED` / `GAME OVER` label in the HUD. There is no way to start a run, learn the goal, or play again without reloading the page — and reloading always gives the same map. A start menu plus an end-of-run result screen closes the loop into an actual game: title -> run -> result -> play again or back to title.

## What Changes

- Add a **title screen** shown on load with the `SPACE-A` title, a `START` button and a `HOW TO PLAY` button. `HOW TO PLAY` opens a help panel (goal: dock at the station before fuel or oxygen runs out; queue up to 4 actions; tap tiles or the HUD) with a back/close control returning to the title.
- **START** begins a run with a **fresh random seed** drawn from the browser (`port.js`), so each run has a different map. `init : Seed -> Model` stays pure and deterministic for tests.
- Add a **result screen** when a run ends: the frozen, dimmed world stays visible behind a centered panel showing `DOCKED` or `GAME OVER`, the turns taken, and `PLAY AGAIN` / `TITLE` buttons. `PLAY AGAIN` starts a fresh run with a new random seed; `TITLE` returns to the title screen.
- Introduce a separate **screen state** (`Title`, `Help`, `Playing`, `Result`) on the model; the existing `Status` (`Playing`/`Won`/`Lost`) remains the game outcome. Game input (tile taps, hover, HUD and tile-menu actions, frame-driven execution) only acts while on the `Playing` screen.
- Title, help and result screens are drawn on the existing canvas in the pixel-art style, and their buttons are hit-tested by the same canvas pointer routing as HUD and menu buttons. No DOM controls are added.
- All screens re-render on viewport resize and redraw on state change, as the canvas already does.

## Capabilities

### New Capabilities
- `game-flow`: the run lifecycle on the canvas — title screen and its buttons, the how-to-play panel, starting a run with a fresh random seed, the result screen with turns taken, and the play-again / title transitions.

### Modified Capabilities
- `canvas-hud`: pointer hit-testing and canvas drawing must cover the title, help and result screens in addition to the world, HUD and tile menu; the world, HUD and tile input are inactive outside the playing screen.

## Impact

- `src/Main.elm`: new `Screen` type and `screen` field on `Model`, new messages/ports for screen buttons and a fresh seed, `init`/`update` gating input by screen, `drawView` extended with screen payload (title, help, result panel) and `hud`/`menu` suppressed outside `Playing`, `main` starting on the title screen.
- `src/port.js`: drawing of the title screen, help panel and result overlay with the existing bitmap font, hit-testing of their buttons and routing to Elm, and a seed port (e.g. `newSeed : () -> Cmd` / `seedRequest` or an `int` port) supplying a random seed.
- `index.html`: no change expected (single canvas, no DOM UI).
- `tests/GameTest.elm`: tests for the screen state machine, starting a run with a given seed, result data (outcome, turns), play again / title transitions, input ignored outside `Playing`, and draw payload for each screen. Existing `init 42` tests stay valid.
- `openspec/specs/game-flow` (new) and `openspec/specs/canvas-hud` (modified) after archive.
