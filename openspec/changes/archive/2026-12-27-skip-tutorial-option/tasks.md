# Tasks

## 1. Tutorial preference in the model and storage

- [x] 1.1 In `src/Main.elm`, add `tutorialEnabled : Bool` to `Model` (default `True` in `init`), carry it through `startRun` and the `turn > 0` branch of `restoreRun` (copy `current.tutorialEnabled`), and add `encodeSettings` / `decodeSettings` helpers for `{"tutorial":bool}` with a malformed/absent value decoding to `True`; verify with unit tests in `tests/GameTest.elm` that the default is `True`, that toggling off survives a simulated reload, and that malformed or empty settings decode to `True`
- [x] 1.2 In `src/Main.elm` add ports `settingsState : String -> Cmd msg`, `loadSettings : () -> Cmd msg`, `settingsLoaded : (String -> msg) -> Sub msg`, and msg `SettingsLoaded String`; in `src/port.js` add `SETTINGS_KEY = "spacea.settings.v1"` beside `SAVE_KEY` and subscribe/send the raw string; request `loadSettings ()` from `init` beside `loadState ()` and subscribe `settingsLoaded`; handle `SettingsLoaded` by decoding and setting `tutorialEnabled` when the page is on the title and the player has not toggled yet; verify with a test that `SettingsLoaded` updates the title toggle label and that a later `SettingsLoaded` does not undo a toggle already made on this page, and with `devenv shell --no-tui -- build` that the ports compile

## 2. Title screen toggle

- [x] 2.1 In `src/Main.elm` `drawView`'s `ScreenTitle` block, append a button `{ id = "tutorial", label = tutorialToggleLabel model, enabled = True }` after `How to play`, where the label is `"Tutorial: on"` when `tutorialEnabled` and `"Tutorial: off"` otherwise; verify with tests that `titleLabels` reads `[ "Start", "How to play", "Tutorial: on" ]` with no save and `[ "Start", "Continue", "How to play", "Tutorial: on" ]` with a save, and that the drawn toggle rect stays inside the world area at 1280x720 and a narrow window
- [x] 2.2 In `src/Main.elm` `updateScreen`, handle action `"tutorial"`: flip `model.tutorialEnabled`, return the updated model with `settingsState (encodeSettings ...)` and stay on `ScreenTitle`, leaving `saved`, screen and run state unchanged; verify with tests that activating `"tutorial"` flips the flag, changes the drawn label to `Tutorial: off` and back to `Tutorial: on`, leaves `screen == ScreenTitle` and `saved` unchanged, and issues a non-`Cmd.none` command

## 3. Skipping the tutorial

- [x] 3.1 In `src/Main.elm` `advanceDialogue`, when the last starting-dialogue line closes with `status == Playing` and no tutorial exists, create `Just initialTutorial` only when `model.tutorialEnabled` and otherwise leave `tutorial = Nothing`; verify with tests that with the preference off, `START` then dismissing the dialogue ends with `tutorial == Nothing`, `interactive == True`, the full cockpit drawn and no tutorial highlight, and that with the preference on the same sequence still opens the tutorial at `TutorialPath` with the empty cockpit
- [x] 3.2 Verify with tests that `PLAY AGAIN` and `CONTINUE` of a seed-only (`turn == 0`) save follow the preference (tutorial skipped when off, opened when on), and that `restoreRun` of a `turn > 0` save with a tutorial in progress resumes the saved tutorial step even when the preference is off
- [x] 3.3 Verify with tests that the tutorial preference is not reset or cleared by `TITLE`, run end (`ScreenResult`), `START` or `PLAY AGAIN`, and that the starting dialogue still shows its two narrative lines and still gates input whether the preference is on or off

## 4. Existing tests and checks

- [x] 4.1 Update the existing title-button assertions in `tests/GameTest.elm` (game flow and persistence groups, including `titleLabels` expectations at the "title screen draws the SPACE-A title and its buttons", "title shows Continue only with a save", "reloading with a seed-only save shows Continue on the title", "reloading with a finished-turn save shows Continue and resumes the run", "a corrupt or wrong-version save loaded from storage leaves the title without Continue" tests) to include the tutorial toggle label, and run `devenv test` so the whole suite passes
- [x] 4.2 Run `devenv shell --no-tui -- build` and confirm `elm make` succeeds with the new ports and no `src/port.js` errors

## Workflow follow-up

- Verify in the browser that the title toggle flips the label, survives a reload, and that a new run with the tutorial off still plays the two starting-dialogue lines and then lands in normal gameplay.
- Archive the change after the project's review requirements are satisfied, syncing `game-flow`, `tutorial` and `state-persistence` to the main specs.
