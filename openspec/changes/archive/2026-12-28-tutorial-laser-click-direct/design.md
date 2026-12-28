# Design

## Context

See proposal.md — Why. Relevant current state in `src/Main.elm`:

- Tutorial steps: `TutorialPath`, `TutorialLaserSlot`, `TutorialLaserTarget`
  (turn 1, `ringMineableCell` at `(-1,-1)`), `TutorialSalvagePath`,
  `TutorialSalvageLaserSlot`, `TutorialSalvageTarget` (turn 2, `ringIceCell`
  at `(1,1)`), `TutorialScanSlot`, `TutorialScanTarget`, `TutorialSubmit`.
- `tutorialAllows`: `TutorialLaserSlot` / `TutorialSalvageLaserSlot` accept
  only `isSlotThreeMsg`; `tapOnLaserTarget` / `tapOnSalvageTarget` accept a
  `TapTile` on the phase's resource tile only while `laserArmed model`.
- `tutorialAfter`: the slot-step branches advance only when `laserArmed after`
  (opening the mining dialogue once on turn 1 via `miningCued`, then moving to
  the target step); the target-step branches advance when
  `lastQueuedLaser after` and the phase's queued-hit count (`queuedDebrisLasers`
  / `queuedIceLasers`) grew, firing the scrap / O2 / fuel cues or opening
  `TutorialSubmit`.
- `nextCue`: after a cue dialogue closes it chains the remaining cues
  (`TutorialSalvageTarget` O2 -> fuel -> `TutorialSalvageLaserSlot`;
  `TutorialLaserTarget` scrap -> `TutorialLaserSlot`).
- `tapTile`: with no ability armed, a click on a known mineable tile goes
  through `laserCommitOrPath` -> `laserCommit`, which appends the shortest path
  to an adjacent reachable tile plus `Laser target` (here just `Laser target`,
  since the queue end is adjacent) and disarms.
- `drawView` tutorial highlight: `TutorialLaserTarget` / `TutorialSalvageTarget`
  highlight the resource only while `laserArmed`; `TutorialLaserSlot` has no
  tile highlight; `TutorialSalvageLaserSlot` uses `tutorialRoute`, whose
  branch requires `model.ship == { x = 0, y = 1 }` (false while the moves are
  only queued), so it highlights nothing during play.
- `src/port.js` `drawTutorialOverlay` draws every `tutorial.tiles` entry and
  blinks only `"path"` / `"laser-target"`.

## Goals / Non-Goals

**Goals:**
- Let the player click the highlighted resource at the laser slot step and the
  laser target step, armed or not, reusing `tapTile`'s existing direct-click
  path unchanged.
- Keep the armed flow, the cue order and the scripted hit counts identical to
  today.

**Non-Goals:**
- No change to normal (non-tutorial) play, the mining rules, the save format
  or `saveVersion`.
- No new tutorial step or persisted field; `port.js` unchanged.

## Decisions

- **Widen the two tap guards and the two slot-step guards instead of adding a
  tutorial commit path.** `tapOnLaserTarget` / `tapOnSalvageTarget` drop the
  `laserArmed` condition (tile match only); `tutorialAllows` accepts
  `isSlotThreeMsg msg || tapOnLaserTarget msg model` at `TutorialLaserSlot`
  and `isSlotThreeMsg msg || tapOnSalvageTarget msg model` at
  `TutorialSalvageLaserSlot`. `tapTile` already queues `[Laser target]` for an
  unarmed click on a known mineable tile whose queue end is adjacent, which is
  exactly the tutorial state at both steps. Alternative: a tutorial-specific
  queue branch — rejected, duplicates `laserCommit`.
- **Advance from the slot steps with the same hit rule as the target steps.**
  In `tutorialAfter`, the `TutorialLaserSlot` and `TutorialSalvageLaserSlot`
  branches gain an `else if lastQueuedLaser after && <phase count> after >
  <phase count> before` arm that mirrors the matching target branch: set the
  step to the target step while the cue runs so `nextCue` chains the follow-up
  cues as today (turn 1: Submit on the third hit; turn 2: `CueOxygen` then
  `CueFuel` via the `TutorialSalvageTarget` branches, Submit on the second
  hit). Alternative: leave the step at the slot step during the cue — rejected,
  `nextCue` keys the O2/fuel chain on `TutorialSalvageTarget`.
- **Mining dialogue once on the first direct click.** A direct first hit at
  the turn-1 slot step cannot arm, so the slot branch opens the mining dialogue
  itself (`step = TutorialLaserTarget`, `cue = CueMining`, `miningCued = True`)
  and `nextCue` gains one branch: when `step == TutorialLaserTarget`,
  `miningCued`, `not scrapCued` and `queuedDebrisLasers model > 0`, start
  `CueScrap` before the existing `scrapCued -> TutorialLaserSlot` branch. The
  `queuedDebrisLasers > 0` check keeps the armed flow (no hit queued yet after
  arming) from starting the scrap cue early.
- **Highlight the resource on both laser steps regardless of arming.** In
  `drawView`, `TutorialLaserSlot` and `TutorialLaserTarget` highlight
  `ringMineableCell`; `TutorialSalvageLaserSlot` and `TutorialSalvageTarget`
  highlight `ringIceCell`; the now-unused `TutorialSalvageLaserSlot` /
  `TutorialSalvageTarget` branches of `tutorialRoute` are dropped. The slot
  steps' outline is steady (`port.js` only blinks `path` / `laser-target`
  tiles) while the slot `3` blink stays the cue; no `port.js` change.

## Risks / Trade-offs

- [A direct first hit opens the mining dialogue and then the scrap cue, two
  dialogues in a row] → Matches the armed flow (arming opens mining, the hit
  opens scrap) and the spec's "before the scrap cue"; the player sees the same
  sequence either way.
- [Highlighting the resource at the slot step could read as a second target]
  → The slot `3` border still blinks as the primary cue; the tile outline
  shows what a direct click hits.
