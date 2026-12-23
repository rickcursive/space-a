# Proposal

## Why

Reloading the page (or closing and reopening the tab) resets the game to the title screen and loses the current run: position, fog knowledge, resources, spare parts, upgrades and tutorial progress. A short session on the canvas game should survive a reload, so the player can pick up where they left off.

## What Changes

- Persist the run state in the browser's `localStorage` under a versioned key, saving after each turn has fully resolved and after station-screen actions (refuel, upgrade, undock), clearing it when a run ends, returns to the title, or a new run starts.
- Add a `CONTINUE` button to the title screen, shown only when a valid save exists. `CONTINUE` restores the saved run on the playing or station screen; `START` discards any save and begins a fresh run with a new random seed.
- Save the resting run subset of `Model`: seed, ship position and heading, fuel, oxygen, turn, salvage parts, upgrades, known/collected tiles, status, endReason, screen, and tutorial step/flags. World tiles, corridor path and index regenerate from the seed; transient fields (`exec`, `queue`, `armed`, `hovered`, `dialogue`, clocks, camera) are not saved.
- Save the seed only for a run with no resolved turn yet (`turn == 0`): `CONTINUE` replays `startRun` with that seed so the intro dialogue and tutorial run from the top.
- Add `elm/json` encoders/decoders for the saved payload (round-trip tested) and thin JS `localStorage` port handlers in `src/port.js`.
- Clear/invalid/mismatched-version saves are ignored and treated as no save (title shows `START` and `HOW TO PLAY` only).

## Capabilities

### New Capabilities

- `state-persistence`: browser-local persistence of the active run: what is saved and when, the versioned storage format, restore on `CONTINUE`, clearing on run end/title/new run, and tolerating missing or corrupt saves.

### Modified Capabilities

- `game-flow`: the title screen gains a `CONTINUE` button when a save exists; `START` and `PLAY AGAIN` discard any saved run; `TITLE` clears the save; the title-on-load requirement is qualified by the presence of a save.

## Impact

- `src/Main.elm`: encode/decode of the saved run state, new `CONTINUE` title button and `ScreenAction "continue"` handling, save/clear hooks in turn completion (`finishPhase` tick end), station actions, `startRun`, and `"title"`/`"end-run"`, new ports `saveState` / `loadState` (or `flags`), `init` decoding the loaded save.
- `src/port.js`: `localStorage` read/write for the `saveState`/`loadState` ports and wiring them at startup.
- `tests/GameTest.elm`: encode/decode round-trip tests, save-decision tests (when a turn ends vs mid-execution vs station action), title button visibility and `CONTINUE`/`START`/`TITLE` behavior tests.
- `openspec/specs/game-flow/spec.md` and new `openspec/specs/state-persistence/spec.md` synced when archived.
- No new dependencies (`elm/json` is already direct); no new assets; no rule changes.
