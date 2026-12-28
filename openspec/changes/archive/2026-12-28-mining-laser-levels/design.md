# Design

## Context

See proposal.md - Why. Current state that shapes the approach:

- `laserWithEvents` (src/Main.elm) hard-codes `abs (target.x - model.ship.x) + abs (target.y - model.ship.y) == 1` and on failure emits `Mined target noYield`, so the beam cue still plays and the slot is spent.
- `laserCommit` looks at the four `cardinalDeltas` neighbours of the target, keeps those present in `reachableCells` parents, and appends the shortest path plus `Laser`.
- `lastSlotLaserTarget` picks the first known mineable tile among the four neighbours of `queueOrigin`.
- `outlineCells` and the armed-laser hover mark already go through `laserCommit` / `isKnownMineable`.
- `Upgrades` is a 4-field record with `UpgradeTrack` constructors, `upgradeCost` (doubling formula, scanner table 5/15/40/100), `upgradeMaxLevel`, `upgradeLevel`, `setUpgradeLevel`, `upgradeTrackId`, `upgradeTracks`, and `stationViews`.
- The station panel draws a row per upgrade track; `rowKind` maps `scanner` to `"scan"` (icon only, no gauge) and everything else to `"fuel"`, `"oxygen"` or `"slots"`. `src/port.js` draws each kind.
- Save v5 encodes upgrades with `upgradesEncoder`; `upgradesDecoder` already decodes `scanner` with `JD.maybe ... |> Maybe.withDefault 0`.

## Goals / Non-Goals

**Goals:**
- One range value derived from the upgrade level, used identically by commit, last-slot shortcut, outline, hover mark and execution.
- Out-of-range `Laser` is a silent no-op phase, not a whiff cue.
- Laser track behaves like scanner: same prices, level 0 start, same station row shape, same save tolerance.

**Non-Goals:**
- No change to yields, cycles, hit determinism or the laser cue animation.
- No laser line/beam rendering from ship to target; the existing tile cue stays.
- No new ability slot or targeting UI; targeting stays a tile click.
- No tutorial changes: all scripted shots are from adjacent tiles, which level 0 allows.

## Decisions

**Range helper.** Add `laserRange model = 1 + model.upgrades.laser` next to `scannerRadius`, and a `withinLaserRange model a b` predicate using `abs dx + abs dy <= laserRange model`. Every rule calls these; the literal `== 1` disappears.

**Firing-tile candidates.** In `laserCommit`, replace the four-neighbour list with every coordinate `c` in the Manhattan diamond of radius `laserRange model` around the target that is a key in `parents`. Cost is at most 60 keys at level 4, all dictionary lookups. Existing shortest-path sort and `fits` budget check stay unchanged, so level 0 behaves exactly as today. Ties keep the deterministic diamond enumeration order.

**Last-slot shortcut.** `lastSlotLaserTarget` enumerates the same diamond around `queueOrigin` (nearest first), returns the first known mineable tile. At level 0 that is the current adjacent-first behaviour.

**Silent out-of-range shot.** `laserWithEvents` returns `( model, [] )` when the target is not a mineable tile within range, so no `Mined` event exists and `phasesFor` returns `Nothing`; `startNextPhase` moves straight to the next action with no phase and no cue. This also stops a non-mineable tile from playing the cue, which matches the "no laser fires" rule. Alternative considered: a dedicated `NoShot` event - rejected, it would need a phase and a visual and the spec wants nothing to happen.

**Hover mark.** The armed-laser hover mark is shown only when `laserCommit` succeeds for the hovered tile, so the preview matches what a click commits. Alternative considered: marking every known mineable tile - rejected, a marker that cannot be committed is misleading.

**Station row.** `UpgradeTrack` gains a `MiningLaser` constructor, `upgradeTrackId` maps it to `"laser"`, `rowKind` maps `laser` to `"laser"`, and `makeRow` gives it no gauge like `"scan"`. `src/port.js` draws the laser icon for `r.kind === "laser"` with the same 9 px placement as the scanner row. `ScreenAction "upgrade:laser"` routes to `buyUpgrade MiningLaser`.

**Persistence.** Add `laser` to `upgradesEncoder` and decode it with `JD.maybe ... |> Maybe.withDefault 0`, mirroring the scanner field, so existing v5 saves restore at level 0 without a version bump.

**Price table.** `upgradeCost` shares the scanner branch for both `Scanner` and `MiningLaser` (5, 15, 40, 100) instead of the doubling formula; `upgradeMaxLevel` returns 4 for the laser.

## Risks / Trade-offs

- [Station panel gains a 5th row and may overflow short windows] -> `stationLayout` already steps down through metric tiers and shrinks row height when it overflows; the existing fitting tests cover small windows and must be extended for the 5th row.
- [Tests assert `List.length rows == 4` in several places] -> update those assertions to 5 and add the laser row to the shared-column and fitting checks.
- [A bumped move now produces a turn with fewer visible phases] -> the queue and turn still resolve in order; only the laser phase is skipped. Verify the turn still ends with its single tick.
- [Non-mineable debris clicks no longer show a cue] -> intended by the "no laser fires" rule; the click was already impossible through the normal UI (only known mineable tiles commit), so only direct queue actions are affected.

## Migration Plan

Single commit on the feature branch: code, tests, synced main specs and archived change together. No data migration; old saves decode the laser level as 0. Rollback is reverting the commit.
