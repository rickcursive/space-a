# Design

## Context

See proposal.md — Why. The bug has two independent causes in the current code
(`src/Main.elm`, after main at `f9d6510`):

1. `tutorialAllows` lets every `TapTile` through for tile-targeting steps, and
   `tapOnNextPathTile` / `tapOnLaserTarget` / `tapOnEligible` /
   `tapOnSalvageTarget` only check the tapped world coordinate, not whether the
   tap is the step's action. So `tapTile` runs its normal logic.
2. `tapTile` commits a path only when `model.hovered == Just world`, otherwise
   it just sets `hovered`. On a mouse the hover came from `pointermove` before
   the click, so a click committed directly (`laserArmed` branch also commits
   directly). On touch, `port.js` never sends `tileHover` for a tap (only
   `pointermove` for a mouse does), so the tap always lands in the "preview"
   branch: the arrow path shows, nothing is queued, `tutorialAfter` sees no new
   queued action and never starts the cue dialogue or advances the step.

So the tutorial treats a tap as a commit while the game's tile-selection path
treats it as a preview — the two disagree, and the preview branch is the one
that wins.

## Goals / Non-Goals

**Goals:**
- One tap on the guided tile performs the step action on touch (and on any
  pointer type) with no hover or second tap.
- Off-target taps during a tile-targeting tutorial step change nothing and leave
  no hover preview or target marker.
- No change to non-tutorial touch behaviour, mouse behaviour, or the tutorial's
  highlight/cue/dialogue flow.

**Non-Goals:**
- Changing the two-tap touch rule outside the tutorial.
- Touch panning, gestures, or any new input device handling.
- Restructuring the tutorial state machine.

## Decisions

**Tutorial tile taps bypass hover preconditioning in `tapTile`.** The tutorial
already knows which tile is accepted; the cleanest fix is to commit that
action on the tap rather than requiring `hovered == Just world`. Options:

- (a) In `port.js`, send a `tileHover` before `tileTap` on touch so `tapTile`
  commits on the first tap. Rejected: it changes global touch behaviour, still
  makes off-target taps preview, and leaves the tutorial gating inconsistent.
- (b) In `Main.elm`, treat a `TapTile` during a tutorial step that targets a
  specific tile as a direct commit of the step action (queue the move / laser /
  scan path), independent of `hovered`, and ignore any other tile outright.
  Chosen: keeps the fix in the game logic next to the tutorial rules and works
  for mouse and touch alike.

**Tutorial gating drops the tap in `tutorialAllows` instead of letting it fall
through to `tapTile` preview.** For path, laser target and scan target steps,
only the accepted tile's `TapTile` is allowed; any other `TapTile` returns
`False`, so `updateGame` returns the model unchanged — no hover move, no
preview, no queue change. This matches the existing "wrong actions are ignored"
contract and gives the off-target-tap spec scenario for free.

**Laser target commit also works without hover.** `tapTile`'s `laserArmed`
branch already commits directly (`laserCommit`), so the laser target steps only
need the gating fix; the direct-commit helper must cover the path and scan
steps (and keep the laser branch's behaviour for armed taps).

**Preview overlay is hidden on tutorial tile-targeting steps.** The frame view
currently passes `interactive` through (`model.interactive && model.dialogue ==
Nothing`), which draws reachable borders, queue path and any hovered preview
during the tutorial too. Because off-target taps no longer set `hovered`, the
hover preview naturally disappears; the tutorial's own highlight remains the
only guide. If the tutorial's existing `interactive` value already suppresses
those overlays at the path step (it does not change `interactive` at
`TutorialPath`), either approach leaves the same visible result; the design
keeps `interactive` semantics untouched and relies on `hovered` staying
`Nothing`.

## Risks / Trade-offs

- [Tests that pre-hover then tap still pass] → Keeping the commit path
  accepting an already-hovered accepted tile as well as a direct tap avoids
  breaking the mouse flow and the existing test helper pattern; new tests
  cover the no-hover tap explicitly.
- [Scan target step with Scan armed relies on `hovered` for the armed marker]
  → The scan target step's eligible tiles are computed from `model.armed ==
  Just Scan`, not from `hovered`; the direct commit reuses `scanTargetFits`, so
  the armed flow is unchanged.
- [Focus/select on touch can fire both `pointermove`-like emulation and click]
  → `port.js` only sends `tileHover` for `pointerType === "mouse"`; a touch tap
  arrives as one `click`, so a single direct commit is the only effect.
