# Tasks

## 1. Beam and clear-path helpers

- [x] 1.1 Add `laserBeam : Model -> Coord -> Coord -> List Coord` in `src/Main.elm` (tiles strictly between two aligned coords, nearest first; `[]` if unaligned), `laserPathClear model from to` (no crossed tile `blocksMovement` or `Station`), and `canLaserShot model from target = withinLaserRange model from target && laserPathClear model from target`. Verify: `devenv shell --no-tui -- build` clean and existing tests pass with `devenv test`.
- [x] 1.2 Apply `laserPathClear` to `laserCommit` candidate filtering and `lastSlotLaserTarget`; verify with `devenv test`.

## 2. Beam execution: fog reveal and first-object stop

- [x] 2.1 Rework `laserWithEvents`: after range + target-mineable checks, walk `laserBeam`, add crossed tiles to `model.known` up to the first `blocksMovement`/`Station` tile, mine the first blocker if mineable (using its own `hitsOn` index and `yieldFor`), cancel (no cue/cycle/yield, reveal kept) if the first blocker is non-mineable or the station. Verify: `devenv test` and build clean.
- [x] 2.2 Verify the range check remains enforced and out-of-range/non-mineable-target early return is unchanged.

## 3. Tests in `tests/GameTest.elm`

- [x] 3.1 Add tests for `laserBeam`/`laserPathClear`/`canLaserShot`: non-mineable debris, mineable debris/ice, station and freighter part block; empty and unknown between tiles do not; multiple blockers. Verify with `devenv test`.
- [x] 3.2 Add targeting tests: revealed blocker makes a tile not committable (armed and unarmed); last-slot shortcut skips a blocked tile and arms Laser; a target behind a blocker is mined from a clear firing tile on its side. Verify with `devenv test`.
- [x] 3.3 Add execution tests: a blocked/fogged shot reveals crossed unseen tiles; a fogged mineable in the beam is mined instead of the clicked target; a fogged non-mineable blocker cancels the shot (no cue, cycles/resources/position unchanged, slot consumed) yet still reveals up to it; reveal stops at the first blocker; an adjacent shot reveals nothing. Verify with `devenv test`.

## 4. Verification

- [x] 4.1 Run `devenv test` and `devenv shell --no-tui -- build` (both green) and `openspec validate laser-clear-path --strict` (no errors).

## Workflow follow-up

- Archive with `openspec archive change laser-clear-path` after implementation, syncing `mining`, `fog-of-war` and `tile-navigation` main specs.
