# Tasks

## 1. Payload split and compact tile string

- [x] 1.1 In `src/Main.elm`, split `DrawView` into `world : WorldView` (`width`, `height`, `tileSize`, `camFracX`, `camFracY`, `tiles : String`) and `frame : FrameView` (remaining fields); verify `devenv shell --no-tui -- build` succeeds.
- [x] 1.2 Replace the `TileView` list with the fixed-width tile string encoder (two chars per tile: kind/vis code + rock variant) in `drawView`; emit an empty tile string on `ScreenTitle`/`ScreenHelp`; verify with a test that the string length is `2 * cols * rows` and a revealed tile decodes to the expected code.
- [x] 1.3 Update `tests/GameTest.elm` references from `view.tiles`/`view.hud`/`view.borders`/`view.cue`/`view.target`/`view.screen`/`view.camFracY` to the new `view.world.*`/`view.frame.*` shape, keeping behavior assertions; run `devenv test`.
- [x] 1.4 In `src/port.js`, read the world fields from `view.world` and the per-frame fields from `view.frame` in the draw handler, layout helpers and pointer handlers; verify the game renders in the dev server.

## 2. Elm view cost

- [x] 2.1 In `src/Main.elm`, compute `reachableCells` once in `drawView` only when `model.interactive`, and pass the result into `reachableBorders` instead of recomputing; verify `devenv test` passes (navigation and layout tests).
- [x] 2.2 Add `corridorIndex : Dict ( Int, Int ) Int` to `Model` (built in `init` from `corridorPath`) and use it in `blocked`, `tileViewAt` and `moveWithEvents` instead of the linear scan; keep `tileAtWith`/`corridorIndexIn` behavior unchanged; verify `devenv test` passes (world-grid tests).
- [x] 2.3 Update any test helpers that construct `Model` records for the new field; run `devenv test`.

## 3. Cached tile layer in `port.js`

- [x] 3.1 Add an offscreen tile-layer canvas; compare `width`, `height`, `tileSize`, `camFracX`, `camFracY`, `tiles` with the last render and re-render the visible tiles into the layer only on mismatch; verify during execution that tiles are not re-rasterized while the ship/cue/HUD animate.
- [x] 3.2 Composite each draw in the existing order: blit the tile layer, then overlays (`borders`, `queuePath`, `hoverPath`, `target`), cue, ship/thruster, salvage ghost, HUD/dialogue, tile menu and screens; verify overlays and ship sit correctly over the cached tiles, including during a camera pan.
- [x] 3.3 Verify hover/queue overlay changes redraw overlays without invalidating the tile layer, and that resizing or revealing/collecting a tile re-renders the layer.
- [x] 3.4 Check pointer hit-testing still uses the correct dimensions and layout from the split payload; verify clicking HUD buttons, tiles and menus works at normal and narrow window sizes.

## 4. Integration verification

- [x] 4.1 Run `devenv test` and `devenv shell --no-tui -- build`; verify no regressions.
- [x] 4.2 In the browser, verify title screen, dialogue, interactive hover paths, turn execution animation, salvage/scan/bump/tick cues, tile menu and result screen render and respond correctly, and that the game feels responsive.
