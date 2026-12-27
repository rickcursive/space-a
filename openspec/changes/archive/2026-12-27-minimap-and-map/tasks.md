# Tasks

## 1. Shared fog-honest tile code in Elm

- [x] 1.1 In `src/Main.elm`, extract a pure `cellCode : Model -> Coord -> String` from `tileCodeAt` (same two-character code: kind/visibility digit + variant/station-quadrant digit, using `model.known`, `model.collected`, `stationVisualAnchor model`, `model.cleared`, `model.corridorIndex`) and have `tileCodeAt` delegate to it; verify `devenv test` passes with the existing tile-string tests unchanged and `devenv shell --no-tui -- build` succeeds.
- [x] 1.2 Add tests in `tests/GameTest.elm` that `cellCode` matches the world tile string for the same coordinates (known tiles of every kind, collected salvage as empty, unseen tiles as `0`, station quadrants, and after a station glide the destination footprint stays unseen while the anchor moves); verify with `devenv test`.

## 2. Minimap payload and layout

- [x] 2.1 Add `MinimapView` (`x`, `y`, `w`, `h`, `cols`, `rows`, `cell`, `tiles`, `shipCol`, `shipRow`, `viewCol`, `viewRow`, `viewCols`, `viewRows`) and a `minimap : Maybe MinimapView` field on `FrameView`; in `drawView` build a 25x25 window centred on the rounded camera tile, encode it with `cellCode`, place the panel in the top-right of the world area (2 logical px margin, 1 logical px border), and mark the ship and the visible world rectangle; verify with `devenv test` that the tile string has `2 * 625` chars, unseen tiles are `0`, a known tile decodes to its kind, and the ship cell matches the ship coordinate.
- [x] 2.2 Verify with tests that the minimap is `Nothing` on the title and help screens and present whenever the world is drawn, that it re-centres when the camera or ship moves, and that it does not change the HUD payload/layout; verify `devenv test`.

## 3. Full map payload and layout

- [x] 3.1 Add `MapView` (`x`, `y`, `w`, `h`, `cols`, `rows`, `cell`, `originX`, `originY`, `tiles`, `shipCol`, `shipRow`, `close : ButtonView`) and `map : Maybe MapView` on `FrameView`; in `drawView` compute the bounding box of `model.known` with a 1-tile padding, choose the largest cell size in `4..1` that fits the world area minus a 4 logical px margin, fall back to `cell = 1` centred on the ship tile when even 1 px does not fit, encode the grid with `cellCode`, and add the `CLOSE` button; verify with tests that the grid covers the known bbox, cell size shrinks 4 -> 3 -> 2 -> 1 with growing known sets, and a very large known set keeps the ship centred and clips.
- [x] 3.2 Verify with tests that `map` is `Nothing` while `mapOpen` is false, shows no station on an unseen glided footprint, draws collected salvage as empty, and marks the ship cell; verify `devenv test` and `devenv shell --no-tui -- build`.

## 4. Map open/close state and gating

- [x] 4.1 Add `mapOpen : Bool` to `Model` (init `False`, reset to `False` in `startRun`), force it closed when the screen leaves `ScreenPlaying` (in `updateScreen`, `finishPhase` result/station transitions and `updateGame`), and keep it out of `SavedRun`/`snapshot`/`decodeSave`; verify with tests that a saved run has no map field and a new run starts with the map closed.
- [x] 4.2 Add `MapAction String` to `Msg`, an incoming port `mapAction : (String -> msg) -> Sub msg` wired to it, and handling in `updateGame` before the game-message cases: `"open"` opens only when `screen == ScreenPlaying && dialogue == Nothing && not (executing model)`; `"close"` closes when open; while `mapOpen` is true every other game message except map open/close, `Frame`, `Resize`, `HoverTile` and pan messages leaves the model unchanged.
- [x] 4.3 Extend `KeyAction` handling: `"map"` toggles the map when allowed (open when closed, close when open), `"escape"` closes an open map and is a no-op otherwise; update `tutorialAllows` so map open/close messages are allowed during tutorial steps without changing the step, queue or cue; verify with tests that `M` opens/closes, `Escape` closes only when open, opening does not change ship/queue/resources/turn/known/status, the tutorial step is unchanged, and the map stays closed during dialogue, execution and on title/help/station/result screens.
- [x] 4.4 Verify with `devenv test` that existing game-state, tutorial, persistence and input tests still pass with the new model field and message.

## 5. Canvas drawing and input routing in `src/port.js`

- [x] 5.1 In `src/port.js`, add `drawMinimap(world, frame)` drawing the panel (background, border, tiles at 1 logical px cells with the world palette, unseen cells blank, ship marker, view-window outline) in the world area's top-right, called after world overlays/ship/cues and before `drawScreen`; add `drawMapOverlay(world, frame)` drawing a dim overlay, the map panel with border, `MAP` title, the grid, ship marker and `CLOSE` button, called after `drawScreen` when `frame.map` is present; verify `devenv shell --no-tui -- build` and visually in `devenv shell --no-tui -- dev` at wide and narrow window widths that the minimap sits above the HUD bar, does not cover the debug panel, and the HUD bar is unchanged.
- [x] 5.2 Wire `MapAction`: in `pointermove`, when `lastFrame.map` is present or the pointer is inside the minimap rect, send `tileHover` `null` and return; in `click`, after the existing `shipTap`/dialogue checks, if `lastFrame.map` is present send `mapAction "close"` only when the click is inside `frame.map.close` or outside the map panel and return, else if the click is inside the minimap rect send `mapAction "open"` and return, else keep the existing routing; in `pointerdown` middle-button pan, do not start a pan while `lastFrame.map` is present or when the press lands inside the minimap rect.
- [x] 5.3 In `keydown`, map `KeyM` to `keyAction "map"` and `Escape` to `keyAction "escape"`; verify with `devenv shell --no-tui -- build` and in the dev server that `M` toggles the full map, `Escape` closes it, clicking the minimap opens it, clicking `CLOSE` or outside closes it, and none of these tap a world tile, activate a HUD control or start a middle-button pan.

## 6. Integration checks

- [x] 6.1 Run `devenv test` and `devenv shell --no-tui -- build`; verify no regressions in hover, tile tap, HUD controls, ability slots, dialogue advance, screen buttons, tutorial gating and middle-button panning with the map closed.
- [x] 6.2 In `devenv shell --no-tui -- dev`, check that the minimap and full map stay fog-honest after moving, scanning, collecting salvage and gliding the station, that the full map fits and shrinks cell size as the explored area grows, and that opening the map during the tutorial leaves the tutorial highlight and cue intact.

## Workflow follow-up

- Sync the `world-map`, `canvas-hud` and `tile-navigation` delta specs into `openspec/specs/` and archive the change.
