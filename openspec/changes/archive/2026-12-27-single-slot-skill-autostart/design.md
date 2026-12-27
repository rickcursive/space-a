# Design

## Context

See proposal.md - Why. In `src/Main.elm`:

- `AbilitySlot slot` in `updateGame` (`src/Main.elm:5318`) checks
  `playing && not executing` and dispatches to `toggleArmed Scan`,
  `toggleArmed Ping` or `toggleLaser` (`src/Main.elm:5481`). `toggleArmed` and
  `toggleLaser` disarm when the ability is already armed, refuse when the queue
  is full, and otherwise set `armed` and `interactive = True`.
- Key `1`-`4` and HUD slot buttons route into the same `AbilitySlot` message
  (`hudMessage`, `KeyAction` numeric branch).
- The queue end position is `queueOrigin model` (`src/Main.elm:4392`); a known
  mineable tile check is `isKnownMineable model c` (`src/Main.elm:2343`).
- During the tutorial, `TutorialLaserSlot` accepts slot 3 after each ice hit
  and advances when `laserArmed after`; the third laser is armed when the queue
  already holds `N - 1` actions (`North` + two lasers), so the tutorial relies
  on arming without queueing.
- Queue limit is `actionLimit model` (4 to 6).

## Goals / Non-Goals

**Goals:**
- Activating a skill slot with exactly one slot left queues the skill at the
  queue end in one gesture when it has a valid action there.
- Keep arming/disarming, the reduced-budget preview, execution and the queue
  limit untouched in every other state.

**Non-Goals:**
- Changing what counts as a valid Scan/Ping/Laser target elsewhere, the path
  algorithm or the action limit.
- Changing the tutorial script or its input gating.
- Changing slot drawing, hit-testing or the HUD.

## Decisions

**Handle it inside the slot activation, before arming.** In `toggleArmed` and
`toggleLaser`, the immediate-queue check runs only after the
already-armed branch (so a second click still disarms) and before the arm
branch, and only when `model.tutorial == Nothing` and
`List.length model.queue == actionLimit model - 1`. `Scan` and `Ping` queue
directly by appending the action via `queueAction`. `Laser` looks for a known
mineable tile among the four cardinal neighbours of `queueOrigin model`,
picked in `cardinalDeltas` order, and queues `Laser target`; when none is
found it falls through to the existing arm branch. The immediate-queue branch
clears `armed` (`armed = Nothing`) so a previously armed other ability does
not stay armed at a full queue. Because key and HUD inputs already go through
`AbilitySlot`, no separate routing is added.

- Alternative: queue from the renderer or a new message. Rejected: all slot
  inputs already converge on `AbilitySlot`, and the rule is a pure model
  transition.
- Alternative: make the rule fire during the tutorial too. Rejected: the third
  tutorial laser is armed at `N - 1` actions and the tutorial step advances on
  `laserArmed`, so it would stall or skip the mining dialogue. Keeping the
  tutorial script unchanged is the smaller change.
- Alternative use of the hovered tile as target: rejected - the user chose the
  queue-end tile regardless of hover, so no hover state is consulted.

**No change to preview or HUD.** After the immediate queue the queue is full,
so `reachableCells` gives a zero-move budget and the ability slots are
disabled by the existing `canAdd` condition. The queued skill is drawn as a
committed marker by the existing `scanMarks`/`queue` rendering, and Undo
removes it like any other action.

## Risks / Trade-offs

- [Tutorial regression if the rule fires on guided steps] - gated on
  `model.tutorial == Nothing`; add a test that the laser slot still arms at
  `N - 1` actions during the tutorial.
- [Existing tests that arm a skill at `N - 1` actions expect `armed = Just ...`]
  - update those tests to either use a shorter queue or assert the new queued
    action; check `tests/GameTest.elm` for `armed = Just` fixtures with
    three-action queues.
- [Multiple adjacent mineable tiles] - deterministic `cardinalDeltas` order
  pick; the player cannot choose another without a queue edit (Undo then
  re-arm), which is acceptable for a one-slot shortcut.
