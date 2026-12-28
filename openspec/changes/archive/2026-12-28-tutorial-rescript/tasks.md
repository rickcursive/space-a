# Tasks

## 1. Swap the ring mineables and cycles

- [x] 1.1 In `src/Main.elm` swap `ringIceCell` to `add startCoord { x = 1, y = 1 }` and `ringMineableCell` to `add startCoord { x = -1, y = -1 }` (and the `startingRing` comment); confirm `startingRing`, corridor avoidance and tile lookups follow the constants with no other coordinate literals
- [x] 1.2 In `initialCycles` give the ring `ringMineableCell` 3 cycles and the ring `ringIceCell` 2 cycles (swap the branches)

## 2. Rescript the tutorial step machine

- [x] 2.1 In `tutorialAfter`, `nextCue` and the `tutorialRoute` / `tapOnLaserTarget` / `tapOnSalvageTarget` / `drawView` highlight helpers: turn 1 (`TutorialLaserSlot`/`TutorialLaserTarget` after `TutorialPath`) targets `ringMineableCell`, counts `queuedDebrisLasers` to `tutorialSalvageHits` (3), fires the scrap cue after the first hit and opens `TutorialSubmit` on the third; turn 2 (`TutorialSalvage*`) targets `ringIceCell`, counts `queuedIceLasers` to `tutorialIceHits` (2), fires the O2 then fuel cues after the first hit and opens `TutorialSubmit` on the second
- [x] 2.2 Set `tutorialSalvageHits = 3` and `tutorialIceHits = 2` (ring debris 3 cycles, ring ice 2 cycles) and update `restoreTutorial` so `scrapCued = saved.laserDone` (the scrap cue now fires in the first laser phase); keep the persisted step names and `laserDone`/`salvageDone` keys unchanged
- [x] 2.3 Bump `saveVersion` from 4 to 5 so a mid-tutorial save from the old script is ignored

## 3. Tests

- [x] 3.1 Update `tests/GameTest.elm` starting-ring position tests (`(-1,-1)` debris, `(1,1)` ice), ring cycle/yield tutorial scenarios and mining tests that reference the ring cells' tile kind, directions or cycles
- [x] 3.2 Update the interactive tutorial tests for the swapped script: turn 1 scrap cue and 3 debris hits ending in Submit, turn 2 O2 then fuel cues and 2 ice hits ending in Submit, cockpit reveal order, and the update of both save-version tests to `"version":5`
- [x] 3.3 Run `devenv test` and `devenv shell --no-tui -- build` and verify all tests pass

## Workflow follow-up

- Archive the change after review and sync the `tutorial`, `world-grid`, `mining` and `station-hub` specs.
