# Design

## Context

See proposal.md - Why.

Current implementation points this design builds on:

- `stationReach = 32` (`src/Main.elm:4188`) is the single constant feeding `stationGlidePath`'s bounded BFS (`src/Main.elm:4231`).
- The undock handler (`src/Main.elm:4556`) decides whether the station glides with `model.stationAnchor == stationCoord`, i.e. only when the station still sits on its initial `(16, 0)` anchor. Everything else in that branch (clearing the old footprint, moving the anchor, starting the `Glide`) already works per-glide.
- `Glide`, `glideEndSteps` and the visible-only animation are independent of the reach; they take the path as data.
- `Ping` is a new `Action` next to `Scan`; the ability bar already has empty slots `2`-`4` (`ability-bar` spec), arming/queueing/undo is generic over armed abilities, and `Phase` (`src/Main.elm:3372`) plus `CueView` (`src/Main.elm:348`) plus `MarkView` (`src/Main.elm:150`) are the existing hooks for a new action's execution and rendering.
- `SavedRun` (`src/Main.elm:2478`) has no hop counter today; `saveVersion = 2` (`src/Main.elm:2497`) must be bumped.

## Goals / Non-Goals

**Goals:**
- The undock branch always glides, with the reach driven by a persisted hop count: `32 + 16 * hops`.
- `Ping` as a second ability slot that reuses the existing armed-ability and queue machinery unchanged.
- Ping result shown as a short-lived flash on the ship, with no fog, map or resource side effects.
- Save compatibility: an old-version save is ignored (existing tolerant-storage rule), so no migration code is needed.

**Non-Goals:**
- No depth-banded world tile mix; `seededTile` keeps its thresholds for every coordinate.
- No new HUD surfaces, map markers or persistent ping state.
- No change to the glide's fog-honest animation, destination determinism or obstacle-cluster rule beyond the reach.

## Decisions

**Hop count as explicit run state, not derived from the anchor.** The old "only when anchor == stationCoord" test is replaced by a persisted `stationHops : Int` (glides made so far, starting at 0). Deriving hops from the anchor is impossible because the station can return near its old anchor; deriving it from the turn counter would be unstable. `stationReach hops = 32 + 16 * hops` drives the glide path. Undock increments `stationHops` in the same update that moves the anchor, and the existing persist-after-msg path saves it, satisfying the "undock save is not blocked by the glide" rule.

**Ping lives in the existing ability machinery.** `Action` gains `Ping`; `toggleArmed`, `addAction`, the queue preview (`previewStep`), the ability slot payload and the marker rendering are already generic over the armed action, so Ping only needs: its slot entry (slot 2), a `PingPhase` in `Phase` with a `CueView` kind for the flash, and a classification function `pingStep ship stationAnchor -> cold | cool | warm | hot` using Manhattan distance. Alternatives: a HUD button outside the action queue (rejected: breaks the "one action = one slot = one turn" contract and needs new touch targets); reusing `Scan` (rejected: composes two different meanings and hides which one ran).

**Colour steps by Manhattan distance bands.** Use fixed distance bands rather than a continuous gradient: `hot` within scanner radius (`distance <= 5`, i.e. the ping says "the station is around here"), then `warm` (`<= 15`), `cool` (`<= 32`), `cold` beyond. Exact band widths are tuning constants in one place (`pingStep`); they are not spec-level because the spec only fixes the four ordered steps and "hot = close". The flash reuses `CueView` (kind `ping`), drawn by `port.js` on the ship, so no persistent model state or redraw path is needed.

**Three linear flash pulses and a side-edge hint.** The ping carries `"<step>:<side>"` in its cue: `pingSide` picks the screen edge the station lies toward (`left`/`right`/`top`/`bottom`, horizontal when level). `pingDuration = 3 * 220ms + 2 * 110ms`, and the cue's `progress` is linear (`exec.elapsed / pingDuration`, not eased) so the three pulses are evenly spaced. `port.js` draws the reading colour as the full square border and the station-side edge in the next-hotter step colour, thicker (`5px` vs `2px`), with a spaced palette (`cold` violet, `cool` cyan, `warm` amber, `hot` red). The renderer side (pulse count, border thickness, palette) is verified manually in the browser because elm-test cannot exercise `src/port.js`.

**Save version bump.** Adding `stationHops` to `SavedRun` and its JSON encoder/decoder means old saves fail the version check as before; `saveVersion` becomes 3. This is consistent with the existing "incompatible version is ignored" rule and avoids writing migration code for an experimental game.

**No tile-mix changes.** Explicitly leaving `seededTile` untouched keeps world determinism, known-tile stability and existing tests intact; the band-mix idea belongs to a later change.

## Risks / Trade-offs

- **[BFS cost grows with the ladder]** The glide BFS explores the ball of radius `reach`, so cost is quadratic in the reach; at reach 80+ the frontier and the per-neighbour `clusterSize` checks grow noticeably. Mitigation: the BFS runs once per undock, not per frame; keep `clusterSize` memoised per undock if profiling shows a stall, and revisit only if deep runs feel slow.
- **[Ping bands need tuning against the ladder]** Distance bands fixed in tiles become weak hints once hops are 64+ tiles long. Mitigation: define the bands as a function of the current hop reach or leave them as tuning constants; the spec only requires four ordered steps with `hot` close.
- **[Ping is never wrong, only vague]** Four steps at 80 tiles may force many pings, each costing a turn of oxygen; if that is too punishing, widen the warm/cold bands (tuning, no spec change).
- **[Existing saves invalidated]** The version bump drops any in-progress save once; acceptable for an experimental game and already covered by the tolerant-storage spec.

## Migration Plan

Ship in one change: `stationHops` in model/save (version 3), the undock/glide reach change, the Ping action and cue, renderer slot/flash, tests, then archive with the synced specs. Rollback is the normal revert of the single commit; no external state is migrated (an old-version save is simply ignored).
