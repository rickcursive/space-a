# Tasks

## 1. Starting ring pre-scan

- [x] 1.1 Add `neighbours startCoord` to the initial `known` set in `init`; verify a new `fogTests` test asserts the eight ring tiles are visited at `init` for several seeds while tiles outside the ring stay unseen
- [x] 1.2 Verify the existing fog "scan reveals the 8 neighbours" test still passes by scanning after moving the ship, and add a test that the pre-scan leaves the queue empty, turn 0 and consumes no action slot
- [x] 1.3 Run `devenv test` and verify the fog tests pass

## 2. Starting ring salvage

- [x] 2.1 Add a pure `startingRing : Seed -> List (Coord, Tile)` helper (ring cleared to `Empty`, one `Salvage Fuel` and one `Salvage Oxygen` at two distinct seed-chosen ring cells) and apply it in `tileAtWith` after corridor resolution, keeping `tileAt` on the same path
- [x] 2.2 Add world-grid tests asserting for several seeds that the ring has exactly one fuel, one oxygen and six empty tiles, that placement is identical for the same seed, and that no corridor salvage lands in the ring
- [x] 2.3 Update the known-debris/detour test fixtures (seed 37 `(1,0)`, `findDetour`) to pick debris outside the starting ring, and verify the affected navigation tests pass
- [x] 2.4 Run `devenv test` and verify all world-grid and navigation tests pass

## 3. Tile menu opens only on explicit tap

- [x] 3.1 Remove the `menu = Just anchor` write from the commit branch of `tapTile` so committing a path only appends moves
- [x] 3.2 Update the menu tests that expect the menu after a commit (`committing a reachable tile opens the menu at the queue end`, `a partial committed path still opens the menu`, `committing a path that fills the queue does not auto-submit`, `tapping the endpoint closes the menu`, `tapping another tile closes the menu and previews that tile`) to expect `menu == Nothing` after commit and to open the menu by tapping the queue-end tile
- [x] 3.3 Verify the reopen/close/undo/scan/submit menu tests still pass, and run `devenv test`
