# Tasks

## 1. World tile model and generation

- [x] 1.1 Replace `Tile` with `Empty | Debris | MineableDebris | Ice | Station` and update `blocksMovement`; verify `devenv test` compiles and existing `world-grid` tests are updated to the new kinds
- [x] 1.2 Rewrite `seededTile` to the `modBy 40` distribution (70% empty, 15% debris, 5% mineable debris, 5% ice) and verify tests cover the distribution and determinism
- [x] 1.3 Change `startingRing` to one mineable debris tile and one ice tile derived from the seed, rest empty; verify the ring tests pass (static block: ice at (-1,-1), mineable debris at (1,1))
- [x] 1.4 Remove `Salvage`, `corridorSalvage`, `scheduledAt` and pickup handling from `corridorTile` and `moveWithEvents`; verify the corridor still connects start to station with blocking mineables cleared
- [x] 1.5 Add `initialCycles` (seed+coordinate) and the `hits : Dict ( Int, Int ) Int` model state with a `minedOut` resolver so exhausted tiles resolve to `Empty`; verify unit tests for cycle determinism and exhaustion

## 2. Laser action and mining rules

- [x] 2.1 Add `Laser Coord` to `Action` and wire queue encode/decode and action naming; verify the queue round-trip test passes
- [x] 2.2 Implement the deterministic yield roll (`hash seed` on coordinate and hit index) for mineable debris (50% part) and ice (50% oxygen +2 / 50% fuel +8) with scripted tutorial tiles; verify tests cover yields, whiffs, and same-seed reproducibility
- [x] 2.3 Implement `Laser` execution in `stepWithEvents`: validate the target is an adjacent known mineable tile, increment its hits, apply the yield, emit a `Mined` event; verify instant and timed resolution give identical state
- [x] 2.4 Add laser targeting to the ability bar: slot `3` holds `Laser`, arm/disarm, reserved slot, `3` shortcut, and commit on a known mineable tile (path to an adjacent reachable tile + `Laser`); verify ability-bar tests

## 3. Rendering and feedback

- [x] 3.1 Update `tileCode` and `cellCode` for the new kinds, drop codes `3`/`4` and add codes for mineable debris and ice in `src/port.js` (world, minimap, full map); verify the draw payload test
- [x] 3.2 Draw mineable debris, ice, remaining-cycle variation, the Laser icon/marker and the mining cue (beam/spark plus floating yield) in `src/port.js`; verify canvas draw tests
- [x] 3.3 Remove the fuel/oxygen salvage tile sprites and pickup cue; verify the removed paths have no remaining code references

## 4. Station, tutorial, help and persistence

- [x] 4.1 Remove the pickup part grant and update `station-hub` behaviour/tests for parts (scrap) from mining only; verify station tests
- [x] 4.2 Rework the tutorial to the scripted flow (move, ice lasers, salvage debris lasers, scan) with mining/O2/fuel/scrap cues; verify tutorial tests
- [x] 4.3 Update the `HOW TO PLAY` text to describe mining for fuel and oxygen; verify the help panel test
- [x] 4.4 Persist the hit map in `SavedRun`, bump `saveVersion`, and restore it on `CONTINUE`; verify persistence tests
- [x] 4.5 Update docs/specs references to pickup/drop behaviour in `AGENTS.md` or docs if any; verify `devenv test` and `devenv shell --no-tui -- build` pass
