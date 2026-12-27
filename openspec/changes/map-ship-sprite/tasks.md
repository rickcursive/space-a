# Tasks

## 1. Map ship payload in Elm

- [ ] 1.1 Add `shipHeading : String` to `MinimapView` and `MapView` in `src/Main.elm`, filled in `minimapView` and `mapView` with `headingName model.heading`; verify `devenv shell --no-tui -- build` succeeds and the existing map tests compile with updated record fields.
- [ ] 1.2 Add tests in `tests/GameTest.elm` that both map payloads carry the current heading (`"E"` at rest, the move direction after a move) and that the ship cell still matches the ship tile; verify with `devenv test`.

## 2. Minimap edge clamp

- [ ] 2.1 In `minimapView`, clamp `shipCol` and `shipRow` independently into `0 .. minimapCells - 1` after subtracting the window origin so an in-window axis keeps its value and an out-of-window axis pins to the near edge; verify with `devenv test` that an in-window ship keeps its own cell.
- [ ] 2.2 Add tests that panning the camera far left pins `shipCol` to `minimapCells - 1` in the ship's row, that being off-window in both axes pins to the corner cell, and that the full map's `shipCol`/`shipRow` are never clamped; verify with `devenv test`.

## 3. Rocket marker rendering in `src/port.js`

- [ ] 3.1 Add a small map-scale rocket mask (same red hull, dark outline and cyan canopy tones as `shipMaskN`) and precompute its rotations with `rotatedSet`; verify `devenv shell --no-tui -- build` succeeds.
- [ ] 3.2 Replace the accent `fillRect` ship marker in `drawMinimap` and `drawMapOverlay` with the rotated rocket mask centred on `shipCol`/`shipRow` at 1 logical px per mask pixel, choosing the mask by `shipHeading` with `"N"` fallback; verify `devenv shell --no-tui -- build` and in `devenv shell --no-tui -- dev` that the minimap and full map show the rocket facing the ship's heading, the minimap pins it to the edge when panned away, and the view-window outline and tiles are unchanged.

## 4. Verification

- [ ] 4.1 Run `devenv test` and `devenv shell --no-tui -- build` and verify all tests pass and the build succeeds.
- [ ] 4.2 Run `openspec validate map-ship-sprite` and verify the change is valid (the long-requirement warning on the MODIFIED `canvas-hud` requirement is pre-existing in the main spec).

## Workflow follow-up

- Sync the `world-map` and `canvas-hud` delta specs into `openspec/specs/` and archive the change.
