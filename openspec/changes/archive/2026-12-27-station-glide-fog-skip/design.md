# Design

## Context

See proposal.md - Why. The glide is a transient `glide : Maybe Glide` on the model (`path : List Coord`, `elapsed : Float`) advanced in `advanceGlide` on the frame clock (`moveDuration` 150 ms per step, total `(List.length path - 1) * moveDuration`). `stationAnchor` is already set to the destination when the glide starts, `cleared` already holds the old footprint, and `advanceGlide` ends the glide when elapsed reaches the total, clearing `glide` and re-enabling input. `stationVisualAnchor` maps `elapsed` to a path index for drawing; `tileCodeAt` hides any footprint cell that is not in `model.known`. `known` never changes while the glide runs. The ship and `exec` phases are out of scope: the ship is always visible, and its cues finish on their own timers.

## Goals / Non-Goals

**Goals:**
- Derive the animated glide span from the route and the current visibility set, without touching persisted state.
- Keep the logic pure and testable through `stepFrame` / `stationVisualAnchor`.

**Non-Goals:**
- Changing ship turn execution, cues, camera follow, tick, saves or the renderer.
- Adding any mid-glide fog reveal or making the station reveal tiles.

## Decisions

### Compute `endSteps` once when the glide starts
Store `endSteps : Int` on `Glide` (or derive it from the path and `known` in a helper) as `min N (k + 1)` where `N = List.length path - 1` and `k = largest index whose glide position is visible`. A position is visible when any cell in `stationCellsAt` at that position is in `known`; `index 0` is the start anchor, whose footprint is visited, so `k >= 0` always and `endSteps >= 1`. `advanceGlide` compares elapsed against `endSteps * moveDuration`; `stationVisualAnchor` keeps indexing the full path (it never exceeds `endSteps` because the glide ends there). Deriving in a pure helper on `Model` at glide start and storing `endSteps` avoids re-walking the 33-step route every frame and keeps `stationVisualAnchor` unchanged.
- Alternative: recompute visibility per frame in `advanceGlide`. Rejected: `known` does not change during a glide, and a stored bound keeps the end condition a simple elapsed comparison.
- Alternative: trim `glide.path` itself. Rejected: `stationVisualAnchor` reads `path` and `stationAnchor` is set from `path`'s last element at undock; keeping the full path makes the state self-describing and the test assertions about the destination stay valid.

### Leaving the last visible position includes its beat
The glide plays positions `0..k` for their normal per-tile duration and ends at `(k + 1) * moveDuration`, i.e. when it would move to `k + 1`. This matches "the animation only ends after the object enters its final fog state" for a V->F->V->F route: the station is shown at the later visible position for a beat and then disappears instead of continuing visibly into fog. The destination is still `stationAnchor` at all times.
- Alternative: end at `k * moveDuration` (the instant it lands on `k`). Rejected: the station would never visibly dwell on its last visible tile before vanishing.

### What counts as visible
A glide position is visible when any of its four footprint cells (`stationCellsAt`) is in `known`. Partial knowledge shows part of the 2x2 sprite, so the position is visible. The start anchor's footprint is in `known` at run start, so `k` exists; if `known` were somehow empty, `k = 0` and the glide still plays one beat, which is the safe default.

### Glide end keeps state semantics
When the glide ends early, `advanceGlide` clears `glide` and re-enables input exactly as the full-length end does. `stationAnchor` was already the destination, so no anchor/cleared/fog update is needed; `known` is untouched, so the destination footprint stays unseen.

## Risks / Trade-offs

- [Device time-skipping / large first frame] -> `stepFrame` clamps `dt` to 50 ms, so a short `endSteps` just ends on the next frame; already covered by the existing clamp.
- [Glide ends before any visible motion] -> `endSteps >= 1` always plays at least one beat at the (visible) start anchor.
- [Tests that advance the glide with a fixed number of frames] -> the existing tests advance while `glide /= Nothing`, so they still pass; new tests compute expected end times from `endSteps`.
- [A route's visibility could change if a save restored mid-glide] -> saves are only taken at a resting turn or station action and never mid-glide, so `endSteps` is consistent with the live `known`.
