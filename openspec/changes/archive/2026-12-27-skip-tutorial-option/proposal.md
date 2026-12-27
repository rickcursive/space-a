# Proposal

## Why

Experienced players have to replay the full guided tutorial on every new run, because every run started from `START` or `PLAY AGAIN` walks them through the same cues and forced path. That is helpful once, then becomes friction. The player needs a way to turn the tutorial off from the title screen and have that choice stick.

## What Changes

- Add a `Tutorial` toggle button to the title screen menu (alongside `START`, `CONTINUE`, `HOW TO PLAY`) that flips the tutorial preference between on and off; its label shows the current state (`Tutorial: on` / `Tutorial: off`).
- Persist the tutorial preference in browser local storage under its own key, separate from the saved run, so it survives reloads, run ends and new runs. Default is on; a missing or unreadable value means on.
- When the preference is off, a run started by `START`, `PLAY AGAIN` or `CONTINUE` of an unturned save still opens with the starting dialogue and still requires dismissing it, but after the dialogue closes no tutorial is created: the player lands in normal gameplay with the full cockpit, no highlights, no cues and no input gating.
- A run saved mid-tutorial keeps resuming its saved tutorial step regardless of the preference, since the tutorial was already in progress.
- No change to the starting dialogue's two narrative lines, to the tutorial's own steps, cues or path logic, or to the run save format.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `game-flow`: the title screen additionally offers the `Tutorial` toggle; starting a run from `START` or `PLAY AGAIN` runs the tutorial after the starting dialogue only when the preference is on.
- `tutorial`: the tutorial opens after the starting dialogue only when the tutorial preference is enabled; when disabled no tutorial step, cue, highlight or input gating is shown and the cockpit is full.
- `state-persistence`: the tutorial preference is persisted separately from the saved run and restored on load; a turn-0 save resumed with `CONTINUE` runs the tutorial only when the preference is on; the saved run's tutorial state still wins when the save has a tutorial in progress.

## Impact

- `src/Main.elm`: `Model` gains a tutorial-preference flag; title screen buttons and `updateScreen` handle the toggle; `advanceDialogue` only creates `initialTutorial` when enabled; new `settingsState` / `loadSettings` ports; preference decode/encode helpers.
- `src/port.js`: new localStorage key for the preference (e.g. `spacea.settings.v1`) beside the run save key.
- `tests/GameTest.elm`: title button label assertions updated, new tests for the toggle, persistence and skipped tutorial on `START` / `PLAY AGAIN` / turn-0 `CONTINUE`.
- No changes to the run save format or `saveVersion`.
