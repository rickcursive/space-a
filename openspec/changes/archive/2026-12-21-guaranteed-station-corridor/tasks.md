# Tasks

## 0. Move the station

- [x] 0.1 Change `stationOffset` in `src/Main.elm` from `{ x = 3, y = 0 }` to `{ x = 16, y = 0 }`; update tests that assume the station at `(3,0)` (`winRun`, `station stops the queue mid-execution`, and any coordinate-based station tests) to use `stationCoord`-relative positions or a queue that reaches the new station; verify with `devenv test`

## 1. Blocking predicate

- [x] 1.1 Add `blocksMovement : Tile -> Bool` in `src/Main.elm` (true for `Debris` only for now), replace the inline `Debris` checks in `moveWithEvents` and `blocked` with it, and verify existing tests pass unchanged with `devenv test`
- [x] 1.2 Add a test that `blocksMovement` is the single predicate: a tile that blocks movement is exactly a tile `blocksMovement` reports as true, and verify with `devenv test`

## 2. Corridor construction

- [x] 2.1 Add `corridor : Seed -> List Coord` in `src/Main.elm`: bounded seeded DFS walk with backtracking from `startCoord` toward `stationCoord` inside a box around both, length cap and retries, with a straight-L fallback, producing a simple cardinal path with no duplicate tiles ending at `stationCoord`; verify with tests that the corridor starts at `startCoord`, ends at `stationCoord`, and every step is cardinal and distinct for many seeds
- [x] 2.2 Add `onCorridor : Seed -> Coord -> Bool` and wire the carve into `tileAt` (with `corridorPath` cached on `Model` at `init` and an `inCorridorBox` fast path): corridor tiles whose seeded kind satisfies `blocksMovement` become `Empty`, while seeded salvage and empty tiles on the corridor stay as generated; verify with a test that `tileAt` on corridor tiles is never a blocking kind and non-corridor tiles are unchanged from the seeded roll

## 3. Salvage schedule

- [x] 3.1 Add `corridorSalvage : Int -> List (Int, Resource)` (position along the corridor -> resource) derived from `maxActions`, `startFuel`, `startOxygen`, `salvageAmount` and corridor length as in `design.md`; drop positions `<= 0` or `>= L`; verify with tests that a short corridor (today's length 16) yields no pickups, and a long corridor yields fuel/oxygen at the scheduled positions
- [x] 3.2 Force `tileAt` to return `Salvage Fuel` / `Salvage Oxygen` at scheduled corridor positions; verify with tests that scheduled positions are salvage in `tileAt` and that a scheduled position equal to the station tile is not forced

## 4. Guarantee tests

- [x] 4.1 Add a BFS connectivity test in `tests/GameTest.elm` that for a range of seeds (including the known failure seeds 80, 1581, 3906, 2733) a cardinal path of non-blocking tiles connects `startCoord` to `stationCoord`; verify with `devenv test`
- [x] 4.2 Add a full-pace corridor simulation test over a range of corridor lengths (including lengths below, at, and above the current resource budget, and the current constants) that following the corridor at `maxActions` moves per turn docks and wins before fuel or oxygen reaches zero; verify with `devenv test`

## 5. Integration

- [x] 5.1 Run `devenv shell --no-tui -- build` and `devenv test` and verify both succeed with no warnings
- [x] 5.2 Update `AGENTS.md` only if the description of `src/Main.elm` (rules) no longer covers the corridor/salvage behavior, and verify the wording matches the code
