# Tasks

## 1. Cross-shaped laser range

- [ ] 1.1 Change `withinLaserRange` in `src/Main.elm` to require the two tiles to share a row or column (`a.x == b.x || a.y == b.y`) and be within `laserRange model` Manhattan distance; verify via the updated range-shape test in `tests/GameTest.elm`
- [ ] 1.2 Filter `laserReachOffsets` to the cross (`(d.x == 0 || d.y == 0) && abs d.x + abs d.y <= radius`) keeping the nearest-first order; verify `laserCommit` and `lastSlotLaserTarget` need no changes and `devenv shell --no-tui -- build` succeeds

## 2. Test fixtures for diagonal reach

- [ ] 2.1 Rename and update `the range is a Manhattan diamond` (`tests/GameTest.elm:8536`) to the cross: level 1 accepts `(2,0)`, rejects `(1,1)`, `(2,1)` and `(3,0)`, level 0 accepts `(1,0)` and rejects `(1,1)`; verify with `devenv test`
- [ ] 2.2 Update the level-1 firing tests to use a ship on the same row as the ring debris (`{ x = 1, y = -1 }`, two tiles away) instead of the diagonal `(0,0)` position: `a level-1 laser fires from two tiles away` (`:8571`) and add a diagonal level-1 shot that does not fire; verify with `devenv test`
- [ ] 2.3 Update the level-1 commit, outline and last-slot tests to column/row fixtures: `a level-1 laser commits from two tiles away with no move` (`:3679`) with ship `{ x = 1, y = -1 }`, `a level-1 laser keeps a mineable tile in range inside the outline` (`:3533`) with ship `{ x = 1, y = -1 }`, `Laser queues immediately from range with a level-1 laser` (`:9243`) with queue `[ South, West, South ]` ending at `(-1,2)` three tiles down the ring debris's column; verify with `devenv test`
- [ ] 2.4 Add a commit test that a diagonal mineable tile with only diagonal reachable neighbours stays uncommittable at level 1 and Laser stays armed (diagonal click with no reachable cross firing tile); verify with `devenv test`

## 3. Verification

- [ ] 3.1 Run `devenv test` and `devenv shell --no-tui -- build`; verify both pass and the tutorial tests are unaffected (all scripted shots are adjacent)

## Workflow follow-up

- Sync the delta specs into `openspec/specs/` and archive the change with `openspec-archive-change`; commit code, synced specs and archived change together.
