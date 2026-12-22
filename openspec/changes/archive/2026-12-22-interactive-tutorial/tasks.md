# Tasks

## 1. Tutorial state and step advancement in Elm

- [x] 1.1 Add the `Tutorial` step type (`Path`, `ScanSlot`, `ScanTarget`, `Submit`), the `TutorialCue` type (`Queue`, `Oxygen`, `Fuel`, `Submit`, `Scan`), a `tutorial : Maybe { step, elapsed, scanQueued, queueShown, oxygenShown, fuelShown, submitShown, scanShown, cue }` field on `Model` (init `Nothing`), and `ringFuelCoord`/`ringOxygenCoord : Seed -> Maybe Coord` (pure lookups in `startingRing seed`); verify with `devenv test` that the project compiles and existing tests pass unchanged (`init` stays tutorial-free).
- [x] 1.2 Open the tutorial in `advanceDialogue` when the last dialogue line is dismissed on a playing run (`step = Path`, `elapsed = 0`), advance `elapsed` in `stepFrame`, and clear `tutorial = Nothing` in `startRun` and whenever `screen` becomes `ScreenResult`, `ScreenStation` or `ScreenTitle`; add tests that a new run via `startRun` has no tutorial during the dialogue and lands on `Path` after the dialogue closes, and that the tutorial clears when the run ends.
- [x] 1.3 Add `tutorialAllows : Msg -> Model -> Bool` checked at the top of `updateGame` so only the next tutorial action is accepted (frame, resize and hover always allowed; wrong taps, HUD actions, ability keys, submit and undo ignored without changing state); add tests for gating on each step.
- [x] 1.4 Implement `tutorialRoute`/`tutorialNextTile`: enumerate the walkable routes of the remaining action budget from the queue end (excluding blocked tiles, the ship's tile and already queued tiles), pick the route whose end is closest to the station (preferring one that passes a pending ring pickup), and keep it inside the known tiles before the first Scan is queued; advance `Path` → `ScanSlot` when both pickups are queued, Scan is not queued and `scanFitsSameRound`, `ScanSlot` → `ScanTarget` when armed, `ScanTarget` → `Submit` after a Scan on an unseen tile is queued (only full-queue scan positions are accepted via `scanTargetFits`), and `Path` → `Submit` when the queue holds `maxActions` actions; add tests for the guided tiles, the route rule, the queue filling and the full-queue scan target gating.
- [x] 1.5 Restrict Submit during the tutorial to the `Submit` step with a full queue (drawn disabled otherwise) and disable Undo while the tutorial is active; add tests that short-queue Submit is refused and that Undo is disabled.
- [x] 1.6 Shift the role of `tutorialAfterTurn`: after a submitted turn, resume at the path step if a pickup is still uncollected or the Scan slot step otherwise; end the tutorial once the player submits with the scan queued; keep `ScreenResult` winning on a lost run; add tests.
- [x] 1.7 Add the 3-second cue system: queue/O2/fuel/Submit cues dim the screen, blink the relevant control for 3s, then open the existing dialogue box with the explanation line and resume on dismissal; queuing Scan shows its dialogue immediately and the full cockpit; add tests for each cue, its text and the result screen.

## 2. Staged cockpit reveal

- [x] 2.1 Add `CockpitView` (`queue`, `submit`, `abilities`, `fuel`, `oxygen`, `stats`, `blink`, `blinkOn`, `dim`) to `FrameView`; start empty, reveal queue on the first tile click, the O2 bar on O2 click, the fuel bar on fuel click, Submit only at the Submit cue/step, ability slots with the Scan slot step (same timing as its blink, not during turn execution), and full cockpit after Scan is queued or the tutorial ends; add tests.

## 3. Tutorial payload, frames and overlay in the renderer

- [x] 3.1 Add `TutorialView` to `FrameView` (`step`, `blinkOn`, `tiles`) built in `drawView` from the tutorial step, `modBy 1000 (floor elapsed) < 500` and the highlighted tiles; verify with `devenv test`.
- [x] 3.2 Make the game keep animating and drawing frames while a tutorial step is active (`animating` and `isIdleFrame`); add tests that `frame.animating` is true and `Frame` advances `elapsed`/blink.
- [x] 3.3 In `src/port.js`, draw the staged cockpit from `frame.cockpit` (hiding the parts not yet revealed), the tutorial overlay above the world and HUD: blinking-border highlight around the Scan slot, blinking tile outlines, the blinking cockpit cue, and the dimming overlay that leaves the spotlighted control bright.

## 4. Integration checks

- [x] 4.1 Run `devenv test` and `devenv shell --no-tui -- build` and confirm the full tutorial flow in the browser: dialogue → empty cockpit → first tile click dims/blinks queue and plan dialogue → path to O2 (bar + dialogue) and fuel (bar + dialogue) → Submit cue/dialogue or Scan slot blinking → unseen tile + scan dialogue → full cockpit → Submit → tutorial ends, including a run lost during the tutorial.
- [x] 4.2 Update the `HOW TO PLAY` text if any tutorial copy needs to stay consistent with it (e.g. mention the first-run guide) and verify the help screen still shows correctly.

## Workflow follow-up

- Archive the change after implementation and manual browser verification.
