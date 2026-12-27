# Design

## Context

See proposal.md — Why. In `src/Main.elm` (after main at `2d80de4`) tile input
has two paths:

- `tapTile` (`src/Main.elm:4790`) first checks `tutorialTileTarget` and calls
  `commitTutorialTile` (`src/Main.elm:4873`) for tile-targeting tutorial
  steps; otherwise it falls into the generic flow where a tap only sets
  `hovered = Just world` (`src/Main.elm:4835`) and a second tap on that same
  tile (`model.hovered == Just world`, `src/Main.elm:4821`) appends the path.
- `hoverTile` (`src/Main.elm:4776`) sets `hovered` from mouse `pointermove`
  (`src/port.js:1891`), so on a mouse the click that follows a hover lands in
  the commit branch. On touch `port.js` sends only `tileTap`, so a tap outside
  the tutorial always lands in the preview branch and never commits.

`tutorialTileTarget` (`src/Main.elm:4838`) and `commitTutorialTile` duplicate
the route logic (`queueTutorialPath`, `laserCommit`, the armed-ability path)
that the generic branch already has. The tutorial's `tutorialAllows`
(`src/Main.elm:2167`) already rejects `TapTile` on tiles other than the guided
one during tile-targeting steps (`tapOnNextPathTile`, `tapOnLaserTarget`,
`tapOnSalvageTarget`, `tapOnEligible`).

## Goals / Non-Goals

**Goals:**
- Every tile tap commits the tapped tile directly, in one code path shared by
  normal play and the tutorial.
- Mouse hover stays a pure preview: `hovered` is only ever set by `HoverTile`
  and cleared by `HoverTile Nothing`, a pan start, execution start or a new
  run; a tap never writes it.
- Remove the tutorial-only tile-commit duplication.

**Non-Goals:**
- Changing which tiles are reachable, the path algorithm, the armed-ability
  target rules or the action limit.
- Changing mouse hover preview visuals, the minimap/map, pan or touch gestures.
- New input devices or settings.

## Decisions

**One `tapTile` commit path; drop the tutorial special cases.** In `tapTile`,
the `tutorialTileTarget` branch is removed and the general branches become
unconditional on `hovered`:

- `world == model.ship && List.isEmpty model.queue`: commit an armed ability
  in place when one is armed, otherwise return the model unchanged (no hover
  to clear). This is the branch that already exists; it just no longer clears
  `hovered`.
- `not model.interactive`: unchanged.
- `laserArmed model`: `laserCommit` as today; a tap that does not produce a
  commit (non-mineable or too far) changes nothing (no `hovered = Just world`).
- otherwise: `pathActions model world` — when it yields actions, append them
  (plus the armed ability when one is armed, then disarm); when it yields
  `Nothing`, change nothing.

`tutorialTileTarget`, `commitTutorialTile` and `queueTutorialPath` are deleted.
The tutorial keeps its `tutorialAllows` tap gating exactly as it is, so a tap
on a non-guided tile during a tutorial tile step is still rejected before
`tapTile` runs. Because `tapTile` now commits the accepted tile on any tap, the
tutorial's first-tap commit works without a separate helper.

Alternative: keep the tutorial helpers and only change the generic branch's
`hovered` checks. Rejected: leaves two commit paths that must stay in sync,
which is the duplication this change removes.

**Tap never sets `hovered`.** The two `{ model | hovered = Just world }` results
in the non-armed branches become `model`; the `laserArmed` "Nothing" branch
becomes `model`. `hoverTile` remains the only writer of `Just world`. Since
`drawView` computes `hoveredPath`/`target`/hover markers from `model.hovered`,
a tap leaves the preview unchanged (it shows the mouse-hovered tile, or
nothing when there is no hover), and the committed queue path/markers show the
tap's effect instead.

**Mouse hover keeps previewing while a turn is edited.** `HoverTile` is still
passed through in every state where it was (including the tutorial:
`tutorialAllows` returns True for `HoverTile _`), and `port.js` only sends it
for `pointerType === "mouse"`, so a mouse move over a tile continues to show the
dim path, target box and armed marker. Touch never sends `tileHover` on a tap.

**Ship-tile tap with nothing to do is a no-op.** With an empty queue, nothing
armed and the ship tile tapped, there is no hover to clear and no action to
queue. This matches "taps change state only by committing".

**Tests that previously double-tapped are simplified to one tap.** The
`navigationTests` helpers `tapAt (tapAt on target) target` were encoding the
mouse two-step; after this change one `tapAt on target` commits. Tests that
asserted a first tap previews (hovered set, empty queue) are replaced by tests
asserting the first tap commits and that `hovered` is untouched. Tests that
seeded `hovered = Just …` to drive previews (e.g. hover preview, armed marker
previews) still do so directly.

## Risks / Trade-offs

- [Accidental commits from a stray tap] → a tap that lands on a reachable tile
  now queues the path immediately; Undo removes it and the queue preview is
  still visible, so the cost is one Undo. The HUD Undo and the dim hover
  preview are unchanged.
- [Tests that depended on two taps or on a tap setting hover] → grep for
  `tapAt (tapAt` and `tapTile` assertions; update each expectation to the
  single-tap behaviour rather than keeping a compatibility shim.
- [Tutorial off-target taps] → unchanged: `tutorialAllows` rejects taps on any
  tile other than the guided one before `tapTile`, so the existing scenario
  "Off-target taps leave no preview" still holds.
- [Menu, map, dialogue and execution guards rely on `tapTile` not setting
  `hovered`] → they already clear `hovered` where needed (`beginExecution`,
  `panStart`, map open, `leaveStation`); removing tap's write only makes those
  paths simpler.
