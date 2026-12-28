# Proposal

## Why

Outside the tutorial a known mineable tile can be clicked directly (no ability
armed) to queue the path to an adjacent tile plus `Laser` targeting it. During
the tutorial the laser steps only accept a click while the laser is armed, so
the player who clicks the highlighted resource gets nothing and has to click
slot `3` first. That is inconsistent with the rest of the game.

## What Changes

- During the tutorial, at both laser steps of each scripted turn — the laser
  slot step (`3` blinking) and the laser target step — a tap on the step's
  highlighted resource tile (turn 1 mineable debris at `(-1,-1)`, turn 2 ice at
  `(1,1)`) SHALL also be accepted when no ability is armed: it queues the same
  action a direct click queues in normal play (shortest path to an adjacent
  tile plus `Laser` targeting the tile; here just `Laser` on the tile) and
  advances the scripted step and cues exactly as the arm-and-click flow does.
- The arm-then-click flow stays: activating slot `3` on the laser slot step
  still arms the laser and opens the mining dialogue once, and clicking the
  resource while armed still queues one `Laser`.
- Because the first hit can now be queued without arming the laser, the mining
  dialogue (`MINING WITH THE LASER YIELDS FUEL, OXYGEN AND SCRAP`) SHALL open
  once on the first accepted target click of turn 1 when it has not been shown
  yet, before the scrap cue.
- The resource tile SHALL be highlighted on both the laser slot step and the
  laser target step, whether or not the laser is armed, so the directly
  clickable resource is visible.
- Non-target taps, other tiles, other slots and other steps keep their current
  gating; no change to normal (non-tutorial) play.

## Capabilities

### New Capabilities

(none)

### Modified Capabilities

- `tutorial`: modify "Scripted tutorial turn 1 (mine scrap debris)" and
  "Scripted tutorial turn 2 (mine fuel ice)" so each arm-and-click or direct
  click of the resource queues one `Laser`, and add a requirement
  "Laser steps accept a direct click on the resource" covering the direct
  click at the slot and target steps, the one-time mining dialogue, the
  highlight and the ignored inputs.

## Impact

- `src/Main.elm`: tutorial laser tap guards (`tapOnLaserTarget`,
  `tapOnSalvageTarget`) and the slot-step guards in `tutorialAllows`; the
  `TutorialLaserSlot` / `TutorialLaserTarget` / `TutorialSalvageLaserSlot` /
  `TutorialSalvageTarget` branches of `tutorialAfter` and `nextCue`; the
  `tutorialRoute` / `drawView` highlight for the slot steps.
- `tests/GameTest.elm`: new tutorial tests for the direct click at the slot
  step (turn 1 and turn 2), the mining dialogue on a direct first click, the
  highlight while unarmed, and unchanged rejection of wrong taps.
- `src/port.js`: no change (the tutorial overlay already draws
  `tutorial.tiles` regardless of the armed state; a world tile click is routed
  as `TapTile`).
