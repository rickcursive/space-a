# Design

## Context

See proposal.md — Why. Relevant current state in `src/Main.elm`:

- Starting ring constants: `ringIceCell = add startCoord { x = -1, y = -1 }`,
  `ringMineableCell = add startCoord { x = 1, y = 1 }`; `startingRing` places
  `Ice` at `ringIceCell` and `MineableDebris` at `ringMineableCell`.
- `initialCycles`: `ringIceCell` → 3, `ringMineableCell` → 2; other tiles use
  the seeded 2–5 roll.
- Tutorial step type: `TutorialPath`, `TutorialLaserSlot`, `TutorialLaserTarget`
  (turn 1, ice), `TutorialSalvagePath`, `TutorialSalvageLaserSlot`,
  `TutorialSalvageTarget` (turn 2, debris), `TutorialScanSlot`,
  `TutorialScanTarget`, `TutorialSubmit`. Step names are persisted as
  `"path"`, `"laser-slot"`, `"laser-target"`, `"salvage-path"`,
  `"salvage-laser-slot"`, `"salvage-target"`, `"scan-slot"`, `"scan-target"`,
  `"submit"`.
- `tutorialAfter`: `TutorialLaserTarget` counts `queuedIceLasers` against
  `tutorialIceHits` (3) and runs the O2 → fuel cues before `TutorialSubmit`;
  `TutorialSalvageTarget` counts `queuedDebrisLasers` against
  `tutorialSalvageHits` (2) and runs the scrap cue before `TutorialSubmit`.
- `nextCue`: drives the follow-up cue / return to the laser slot step after a
  cue dialogue closes.
- `tutorialRoute`, `tapOnLaserTarget`, `tapOnSalvageTarget`, `drawView`
  tutorial highlight and `tutorialCockpit` look up the ring cells by constant.
- `tutorialAfterTurn` maps `laserDone` / `salvageDone` to `TutorialSalvagePath`
  then `TutorialScanSlot`.
- Save payload stores the tutorial step, `laserDone` and `salvageDone`;
  `saveVersion = 4`.

## Goals / Non-Goals

**Goals:**
- Swap ring mineables and their fixed cycles so the scripted moves stay the
  same (turn 1: 1 move + 3 hits = 4 actions; turn 2: 2 moves + 2 hits = 4
  actions; turn 3: scan fills the queue).
- Turn 1 teaches scrap (uncapped yield), turn 2 teaches fuel/O2 (capped, with
  room left in the tanks after the two moves of turn 2).

**Non-Goals:**
- Changing tank sizes, yields, caps or the scan turn.
- Renaming the persisted tutorial step names or the `laserDone` /
  `salvageDone` save flags (internal names; behaviour is what changes).

## Decisions

- **Just swap the constants, not the names.** `ringIceCell` becomes
  `(1,1)` and `ringMineableCell` becomes `(-1,-1)`; every reference by
  constant (corridor avoidance, highlight, tap guards, `tutorialRoute`) follows
  automatically. `initialCycles` swaps the ring entries to 3 for
  `ringMineableCell` and 2 for `ringIceCell`. Alternative: rename the constants
  to ringScrap/ringIce — rejected, churn without behavioural value.
- **Swap the hit counts and cue logic in the step machine by swapping which
  step owns which tile.** `TutorialLaserSlot` / `TutorialLaserTarget` (turn 1,
  after `TutorialPath`) target `ringMineableCell`, count
  `queuedDebrisLasers` to 3, fire the scrap cue once after the first hit, and
  go to `TutorialSubmit` on the third. `TutorialSalvageLaserSlot` /
  `TutorialSalvageTarget` (turn 2, after `TutorialSalvagePath`) target
  `ringIceCell`, count `queuedIceLasers` to 2, fire the O2 then fuel cue once
  after the first hit, and go to `TutorialSubmit` on the second. Keep the
  existing step names so `port.js` needs no change. Alternative: new step
  constructors — rejected, step names would change in the save format and the
  renderer.
- **`nextCue` mirrors the swap**: the scrap-cued branch moves from
  `TutorialSalvageTarget` to `TutorialLaserTarget`, and the O2/fuel-cued
  branches move from `TutorialLaserTarget` to `TutorialSalvageTarget`, both
  returning to their own laser slot step. `queuedIceLasers` /
  `queuedDebrisLasers` keep their names; `tapOnLaserTarget`, `tapOnSalvageTarget`,
  `tutorialRoute` and the `drawView` highlight check the swapped ring constants.
- **Keep `tutorialIceHits = 2` and `tutorialSalvageHits = 3`** by name (they
  still count hits on the ice / debris tile), matching the swapped ring cycles.
- **`laserDone` / `salvageDone` stay "first / second scripted laser phase
  done"** so the save keys are unchanged, and `restoreTutorial` maps
  `scrapCued = saved.laserDone` (the scrap cue now fires in the first phase,
  where the mining dialogue cue already lives) while `oxygenCued` / `fuelCued`
  keep coming from `oxygenShown` / `fuelShown`.
- **`tutorialCockpit` / reveal flags**: `stats` shows on `scrapCued` (turn 1)
  and `oxygen`/`fuel` show on `oxygenShown`/`fuelShown` (turn 2), unchanged in
  shape; only the cue order in `tutorialAfter` swaps.
- **Bump `saveVersion` from 4 to 5.** A saved step from the old script (e.g.
  `"laser-target"` or `"salvage-target"`) would resume into the new script
  with the wrong tile and cycle counts; the existing incompatible-version rule
  ignores it and the run restarts.

## Risks / Trade-offs

- [Turn 2 ice hits hit the tank cap] → After turn 1 (one move, tick, no fuel
  gain from debris) fuel is 41 and oxygen 7; the two moves of turn 2 leave fuel
  39, so the first ice hit adds +3 fuel and +1 oxygen (landing at the caps) and
  the second, exhausting hit only grants its 1 scrap. The O2 and fuel cues play
  after the first hit, so the teaching is intact.
- [Tests hard-code ring coordinates] → update the starting-ring, corridor,
  mining yield/cycle and tutorial script/order tests to the swapped constants
  and expected directions (e.g. tapping the ring mineable from `(0,0)` now
  queues `West` + `Laser`).
