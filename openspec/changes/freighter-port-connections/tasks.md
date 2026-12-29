# Tasks

## 1. Port table and rotation in Elm

- [ ] 1.1 In `src/Main.elm` add `partPorts : PartKind -> Int` (N=1, E=2, S=4, W=8; Hull 15, Cargo 15, Cockpit 14, Engine 11) and `rotatePorts : Int -> Int -> Int` (clockwise by `modBy 4 rot`), plus helpers to test a port on a screen delta (`portsAt : PartKind -> Int -> Int` and `portOn : PartKind -> Int -> Coord -> Bool` for a neighbour delta); verify with unit tests asserting every kind's mask at all four rotations against the spec's north/east/south/west cases
- [ ] 1.2 Add tests for `portsAt`/`portOn` covering the Cockpit north face and the Engine south face staying closed at every rotation; run `devenv test`

## 2. Port-aware placement rule

- [ ] 2.1 Replace `adjacentToPart` with `portsConnect : Model -> PartKind -> Int -> Coord -> Bool`: the tile must have at least one orthogonal placed neighbour and every placed orthogonal neighbour must form a mutual port seam with the new part at the given rotation; wire `canPlaceAt` and the preview (`buildPreviewAt` passes `model.buildRot`) to it; verify with tests: acceptance when ports face, rejection on a closed Cockpit nose / Engine exhaust, rejection when one of several neighbours has no mutual seam, acceptance when all shared edges connect
- [ ] 2.2 Update existing `freighter-build` tests that relied on free adjacency (e.g. the adjacency test at `tests/GameTest.elm:9894` and the budget/save placements) to use legal kinds/rotations or first-part placement; verify `devenv test` passes with no Elm warnings
- [ ] 2.3 Verify the hover preview `ok` flag and `PlacePart` agree for a closed-side tile (preview ok = False and tap places nothing) with a test asserting both on the same model

## 3. Renderer: mutual-port links and screen-space clamp

- [ ] 3.1 In `src/port.js` add `freighterPorts = { 0: 14, 1: 15, 2: 11, 3: 15 }` (mirroring `partPorts` in `src/Main.elm`) and a `rotatePortMask(mask, rot)` helper; verify `devenv shell --no-tui -- build` succeeds
- [ ] 3.2 In `renderTileLayer`, compute each `8` tile's rotated port mask from its own kind and rotation, and link a side only when this tile has that port and the neighbour tile is `8` with the opposite rotated port; share one helper with the build preview so `bpLinks` uses the armed kind's port mask at `bp.rot` instead of assuming all sides; verify the build compiles and the tile string/placement tests still pass
- [ ] 3.3 Fix `drawFreighterPart` so the fusion clamp is applied in screen space (screen-side links clamp the screen edge before/after the rotation lookup on the seam's screen side) while the bevel and top-left lighting reclassification stay as they are; verify with `devenv shell --no-tui -- build` and a browser check that a rotated Cockpit/Engine fuses only on its port sides and keeps rounded rims on closed sides

## 4. Integration

- [ ] 4.1 Run `devenv test` and `devenv shell --no-tui -- build`; verify both succeed with no Elm warnings or errors
- [ ] 4.2 In the dev server (`devenv shell --no-tui -- dev`) verify manually: Hull+Cargo fuse on all shared sides; Cockpit placed east fuses only on its port sides and its nose stays rimmed; Engine south exhaust stays rimmed; a tap on a closed side shows the red/not-ok preview and places nothing

## Workflow follow-up

- Archive the change after the project's review requirements are satisfied.
