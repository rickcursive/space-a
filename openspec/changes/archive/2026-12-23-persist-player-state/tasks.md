# Tasks

## 1. Save payload encoding

- [x] 1.1 In `src/Main.elm` define the saved-run payload as a small record (seed, turn, ship, heading, fuel, oxygen, parts, upgrades, known, collected, status, endReason, screen, tutorial) and add `encodeSave : SavedRun -> String` / `decodeSave : String -> Maybe SavedRun` with `Json.Encode`/`Json.Decode`, versioned `"version": 1`, and a seed-only form when `turn == 0`. Verify round-trip tests for a playing run, a station run, a mid-tutorial run and a seed-only run pass in `tests/GameTest.elm`.
- [x] 1.2 Add decode tolerance tests: malformed JSON, missing fields, wrong version and empty string all return `Nothing`; verify these tests pass.
- [x] 1.3 Add `restoreRun : SavedRun -> Model` (calling `init seed` and overriding durable fields, leaving `debug = False`, transient fields at defaults, viewport/prevFrame carried from the current model) and a `snapshot : Model -> Maybe SavedRun` returning `Nothing` while executing or before turn 1 except the seed-only form. Verify tests that `restoreRun (snapshot model)` reproduces the durable fields and that `snapshot` yields the seed-only form for `turn == 0`. Also add a test that `snapshot` of a mid-execution model still returns the previous resting state or `Nothing` as designed and that a restored model produces the same `worldTiles` output.

## 2. Storage ports and wiring

- [x] 2.1 In `src/Main.elm` add `port saveState : String -> Cmd msg`, `port loadState : () -> Cmd msg` and `port stateLoaded : (String -> msg) -> Sub msg`, plus a `StateLoaded String` `Msg` handled in `update` (decodes into `model.saved : Maybe SavedRun`, no draw change needed beyond title buttons). Verify `devenv shell --no-tui -- build` compiles.
- [x] 2.2 In `src/port.js` subscribe `saveState` to `localStorage.setItem("spacea.run.v1", value)` (empty string clears via `removeItem`) and `loadState` to `app.ports.stateLoaded.send(localStorage.getItem("spacea.run.v1") || "")`, each wrapped in `try/catch` so disabled storage behaves as no save. Verify the game still loads with storage available and that a syntax check (`node --check src/port.js`) passes.
- [x] 2.3 Request the load from `main`'s `init` (and send an empty `stateLoaded` when the JS side has nothing), so `model.saved` is populated without blocking the first draw. Verify by code inspection and a `StateLoaded ""` test that the title screen shows no `CONTINUE`.

## 3. Save and clear triggers

- [x] 3.1 Add a `persist : Model -> Cmd Msg` helper returning `saveState` with the encoded snapshot (or seed-only payload) when on `ScreenPlaying`/`ScreenStation`, and `saveState ""` when on `ScreenTitle`/`ScreenResult`. Call it from the tick-end path in `finishPhase` (after `exec = Nothing` and the screen/tutorial update), from `updateScreen` on `"refuel"`, upgrade buys and `"undock"`, and from `SeedReceived` after `startRun`; clear it on `"end-run"` and `"title"`. Verify tests assert the emitted `saveState` payload (via a test helper capturing `Cmd` or by exposing the persisted string through `persist` returning the encoded string separately from the `Cmd`) for: a resolved turn, a lost run, a docked run, a refuel/upgrade/undock, a new run, and `title`/`end-run`.
- [x] 3.2 Ensure `Frame` updates never emit `saveState` (the frame loop must not write to storage). Verify no `saveState` command is produced by `stepFrame` and mid-turn `Frame` messages.

## 4. Title CONTINUE and restore flow

- [x] 4.1 In `drawView` add the `continue` button (`id = "continue"`, label `Continue`) to the title screen buttons when `model.saved /= Nothing`, keeping `START` and `HOW TO PLAY`. Verify tests check button ids/labels with and without a save.
- [x] 4.2 Handle `ScreenAction "continue"` in `updateScreen`: restore `model.saved` with `restoreRun`, keeping viewport/prevFrame and `debug = False`, and set `screen` to the restored screen (playing or station). Verify tests for a saved playing run resuming on the playing screen, a saved station run resuming with the station screen and working `refuel`/`undock`, and a saved mid-tutorial run resuming its tutorial step and shown flags.
- [x] 4.3 Verify `START`, `PLAY AGAIN`, `TITLE` and a lost/ended run clear `model.saved` and that `CONTINUE` is absent afterwards; verify a new run from `START` immediately shows `CONTINUE` after a reload because its seed-only save was written.

## 5. Verification

- [x] 5.1 Run `devenv test` (all existing and new tests pass) and `devenv shell --no-tui -- build` (elm.js builds) from the worktree; verify `openspec validate persist-player-state` still passes.

## Workflow follow-up

- Archive the change after the project's review requirements are satisfied, syncing `game-flow` and adding `state-persistence` to the main specs.
