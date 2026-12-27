# Design

## Context

See proposal.md - Why. The tutorial is created at one point: `advanceDialogue` in `src/Main.elm` sets `tutorial = Just initialTutorial` when the last starting-dialogue line closes and `status == Playing` and no tutorial exists. Everything else already treats `tutorial = Nothing` as normal gameplay: `tutorialAllows`, `tutorialAfter`, `tutorialAfterTurn`, the cockpit-reveal flags in `drawView`, and the `tutorial` hit-testing all key off `Maybe TutorialState`. `startRun` (`src/Main.elm:2429`) opens every run with `dialogue = Just initialDialogue`, `interactive = False`, `tutorial = Nothing`; `restoreRun` calls `startRun` for a seed-only (`turn == 0`) save and otherwise restores the saved tutorial with `restoreTutorial`. The title screen buttons are built in `drawView` (`src/Main.elm:5707-5729`) and handled in `updateScreen` (`src/Main.elm:4514-4544`). Storage is two ports, `saveState : String -> Cmd msg` and `loadState : () -> Cmd msg` with `stateLoaded : (String -> msg) -> Sub msg`, backed by a single `SAVE_KEY = "spacea.run.v1"` in `src/port.js:1254-1275`. The renderer measures every screen menu generically in `screenLayout` (`src/port.js:894-967`), so an extra title button only changes the button list.

## Goals / Non-Goals

**Goals:**
- Keep the skip a single condition at the tutorial-creation point, reusing the existing `tutorial = Nothing` normal-play path.
- Keep the preference completely independent of the run save: no `saveVersion` bump, no change to `SavedRun` or the save payload.
- Keep the title screen menu data-driven (one more entry in `model.screen`'s button list) so the canvas renderer and hit-testing need no new concept.

**Non-Goals:**
- Changing the starting dialogue, the tutorial steps, cues, route or scan logic.
- An in-run "skip tutorial" key or button; the option is set on the title screen before starting.
- A settings screen or persistence of the debug overlay.

## Decisions

### One boolean on the model, not a settings record
Add `tutorialEnabled : Bool` to `Model` (default `True` in `init`; carried through `startRun` and `restoreRun` like `debug` is carried, not reset by `init`). Only one preference exists, so a record or a general settings type would be premature.
- Alternative: put it in `SavedRun`. Rejected: it must survive run end, `TITLE` and `START`, which all clear the save, and it would force a save-version bump.

### Separate storage key and two extra ports
Add `settingsState : String -> Cmd msg` and `loadSettings : () -> Cmd msg` / `settingsLoaded : (String -> msg) -> Sub msg`, backed by a `SETTINGS_KEY = "spacea.settings.v1"` beside `SAVE_KEY` in `src/port.js`. The payload is small JSON (`{"tutorial":false}`) written on every toggle; a missing, unreadable or malformed value decodes to the default (`tutorialEnabled = True`). New ports over reusing `stateLoaded` because the two payloads have different lifecycles (the run save is cleared on run end, the preference is not) and because the existing `stateLoaded` path only populates `model.saved` when on `ScreenTitle`.
- Alternative: a single combined storage object. Rejected: clearing the save on `TITLE` / run end would have to preserve the preference, coupling the two write paths for no gain.
- Alternative: read the preference from `index.html`/`port.js` into the initial model before Elm starts. Rejected: the project keeps all state and decoding in Elm and sends browser data through ports.

### Title toggle is a normal screen button with a stateful label
Append `{ id = "tutorial", label = tutorialToggleLabel model, enabled = True }` to the title screen's button list, where the label is `"Tutorial: on"` / `"Tutorial: off"` from `model.tutorialEnabled`. `updateScreen "tutorial"` flips the flag, issues `settingsState (encodeSettings model)`, and stays on the title screen. No `port.js` change: `screenLayout` already sizes and hit-tests any button list, and `drawScreen` draws it. (The renderer draws the screen payload from `drawView`; the label change comes from the next `drawCmd` in the same update.)
- Alternative: a `HOW TO PLAY` panel checkbox. Rejected in exploration: the title screen is where a returning player looks and it is visible without digging.
- Alternative: a prompt on first `START`. Rejected: adds an extra step to every first run and a second screen state; a persisted title toggle is simpler.

### Skip happens at tutorial creation only
In `advanceDialogue`, when the dialogue closes with `status == Playing` and `tutorial == Nothing`, set `tutorial = Just initialTutorial` only when `model.tutorialEnabled`. When disabled, leave `tutorial = Nothing`. `interactive` returns to `model.status == Playing` exactly as it already does after the dialogue closes, so the player lands in normal gameplay with the full cockpit on the next draw. No other site changes: `startRun` still sets `dialogue = Just initialDialogue` and `interactive = False` (dialogue gating unchanged), and `restoreRun`'s turn-0 branch goes through `startRun` so the same rule applies on `CONTINUE`.
- Alternative: clear the tutorial after it is created. Rejected: `initialTutorial` would briefly drive a draw and `finishTutorialDialogue`/`nextCue` side effects; not creating it is the existing `Nothing` path.
- Alternative: check the preference in `startRun`. Rejected: the dialogue close is where the tutorial actually starts, so gating there covers `START`, `PLAY AGAIN`, turn-0 `CONTINUE` in one place.

### Mid-tutorial saves ignore the preference
`restoreRun` for `turn > 0` restores `saved.tutorial` with `restoreTutorial` untouched. A run saved mid-tutorial keeps resuming its tutorial even if the preference was turned off afterwards; the preference only decides whether a new tutorial starts.
- Alternative: clear `tutorial` on restore when disabled. Rejected: a tutorial already in progress is part of the saved run, and clearing it mid-step would drop the player into a partially revealed cockpit with the tutorial's flags gone.

### Preference carried across runs and resets
`startRun` copies `tutorialEnabled = model.tutorialEnabled` (like `debug`); `leaveStation`, `ScreenAction "title"`, and run-end transitions do not touch it. `restoreRun`'s `turn == 0` branch calls `startRun` so it inherits the current preference; the `turn > 0` branch builds from `init` and must copy `tutorialEnabled = current.tutorialEnabled` so `CONTINUE` of a saved run does not reset the preference.
- Alternative: read the preference lazily from storage on each run start. Rejected: Elm has no synchronous storage read; the value is already in the model from `settingsLoaded`.

## Risks / Trade-offs

- [Existing tests assert the exact title button list] -> Tests at `tests/GameTest.elm` around lines 4334, 6354, 6516, 6528, 6545 expect `[ "Start", "How to play" ]` / `[ "Start", "Continue", "How to play" ]`; update them to include the toggle label (it is always present) and keep order `Start`, `Continue?`, `How to play`, toggle.
- [Title menu height with one more button] -> `screenLayout` grows the box by one button row and centers it; check the tall layout (1280x720, `hudHeight >= 64`, `bh = 24`) still fits the world height (logical 426x240, box ~ 5 rows fits) and note a narrow window shrinks buttons to `bh = 12`; add a test or verify the drawn button rects stay inside the world area.
- [Preference reload ordering] -> `loadSettings` must be dispatched from `init` beside `loadState`; if `settingsLoaded` arrives after the player already toggled, last-write-wins would overwrite the toggle. Mitigate by applying `settingsLoaded` only when no toggle has happened yet (a small `settingsLoaded`/`toggled` check or by tagging the preference as user-set), or accept that the load arrives before any click because it is sent on startup with the initial `Cmd.batch`.
- [Port `settingsState` in tests] -> `Cmd msg` equality is not assumed; tests assert the model flag and the screen payload label, and persistence tests assert encode/decode helpers like the existing save tests.

## Open Questions

- Whether the toggle should also be reachable from `HOW TO PLAY`; deferrable, no spec or approach change needed.
