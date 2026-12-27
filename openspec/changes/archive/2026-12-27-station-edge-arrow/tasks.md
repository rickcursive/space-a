# Tasks

## 1. Station edge arrow payload in Elm

- [x] 1.1 Add a `StationArrow` type alias (`side : String`, `x : Int`, `y : Int`) and a `stationArrow : Maybe StationArrow` field to `FrameView` in `src/Main.elm`; verify `devenv shell --no-tui -- build` compiles with the new field set to `Nothing` in `drawView`
- [x] 1.2 Add a pure `stationArrowAt` helper in `src/Main.elm` that returns the arrow only when the world is drawn, the map is closed, at least one tile of the station footprint at `stationVisualAnchor model` is in `model.known`, and no footprint tile maps inside the shown grid (via `worldToViewport`); pick the side from the larger offset of the footprint centre from the world-area centre (ties pick horizontal), and compute logical `x`/`y` for a 7x7 arrow mask inset 1 px on the chosen edge, clamped so the whole arrow stays inside the world area above the HUD bar; wire it into `drawView` and verify `devenv test` still passes with the existing suite
- [x] 1.3 Add tests in `tests/GameTest.elm` for the arrow payload (describe "station edge arrow"): shown with `side == "right"` when the station is beyond the right edge and `side == "left"` when beyond the left; shown on `"top"`/`"bottom"` edges for vertical offsets; hidden when a footprint tile is in view (including partial entry with only one footprint tile inside the grid), when no footprint tile is known (fog), and while the full map is open; disappears on the next `drawView` when a camera pan brings a footprint tile into the grid and reappears when it leaves the grid again; absent on `ScreenTitle`/`ScreenHelp`; `x`/`y` clamped inside the world area above the HUD bar; verify with `devenv test`

## 2. Draw the arrow on the canvas

- [x] 2.1 In `src/port.js`, after the pickup log and before the minimap/HUD drawing in the `draw` subscriber, draw `frame.stationArrow` with the existing `drawArrow(a.x, a.y, a.side, hudColors.tutorial)` when present; do not add any pointer hit area or change the HUD, minimap, map or tile-layer cache key; verify `devenv shell --no-tui -- build` succeeds and `devenv test` still passes
- [x] 2.2 Confirm the arrow is static (no blink/animation; `frame.animating` and the frame clock are unchanged) and that the tile-layer cache does not depend on it; verify with `devenv test` that camera, layout, minimap and HUD payload tests still pass

## 3. Integration check

- [x] 3.1 Run `devenv test` and `devenv shell --no-tui -- build`; all existing and new tests pass and the build succeeds (the user confirms the yellow edge arrow in the dev server on a narrow window, pointing off the edge in the direction of the station)
