# Design

## Context

See `proposal.md` for motivation and `specs/canvas-hud/spec.md` plus `specs/tile-navigation/spec.md` for required behavior.

Relevant current state:

- `src/Main.elm` is a port module with `elm/html` + `rtfeldman/elm-css` rendering the HUD into `#app` (`view`, `viewMenu`, `menuPosition`, `menuButtonStyle`, `viewActionButton`). `Browser.element` boots from `#app`. `canvasRect` port + `GotCanvasRect` exist only to position the DOM menu.
- `Model.viewport` is the browser window size; `gridSize` derives tile columns/rows as `viewport // (tileSize * pixelScale)` with `tileSize = 16`, `pixelScale = 3`. `drawView` sends `width = cols * tileSize`, `height = rows * tileSize`, `scale = pixelScale`; `port.js` sets the canvas backing store to that size and CSS size to `size * scale`.
- `port.js` draws tiles, overlays, ship, and sends `tileHover` / `tileTap` from pointer events mapped through `getBoundingClientRect()`.
- `index.html` has `#app` (fixed overlay, z-index 1, pointer-events none) above the canvas, which is `margin: 0 auto` block. Nothing prevents body overflow.

## Goals / Non-Goals

**Goals:**
- Elm has no DOM output: game state machine, layout maths, and draw payload only.
- One low-resolution canvas buffer renders world + HUD + tile menu, upscaled to the window with crisp pixels.
- No scrollbars, full viewport used, HUD reserved at the bottom.
- Pointer input decoded in JS to semantic port messages; no DOM buttons remain.

**Non-Goals:**
- Keyboard input.
- Animation, sound, or visual effects beyond a retro pixel look.
- Changing game rules, pathfinding, or the tile menu behavior semantics.
- Layout variants beyond the narrow-window touch layout.

## Decisions

### Logical buffer and scaling
The canvas backing store is a logical buffer whose size follows the window: `logicalW = floor(window.innerWidth / pixelScale)`, `logicalH = floor(window.innerHeight / pixelScale)`, where `pixelScale` is 3 CSS px per logical px normally and 2 CSS px when the window width is below 720 px (the touch layout, so the logical width stays wide enough for the HUD controls). The canvas is CSS-sized to `logicalW * pixelScale` x `logicalH * pixelScale` (fills the window up to a sub-scale strip of at most 2 px), centered with flexbox, `image-rendering: pixelated`, and `ctx.imageSmoothingEnabled = false`. Larger windows therefore show more map; the tile size stays `tileSize = 16` logical px. Alternative: fixed 640x360 buffer with integer letterboxing — rejected because it wastes window area; device-resolution canvas with 3x-scaled HUD drawing — rejected because bitmap text and borders would mix scales.

World tile grid: `gridSize` uses the world area height = `logicalH - hudHeight`, so `cols = max 1 (logicalW // tileSize)`, `rows = max 1 ((logicalH - hudHeight) // tileSize)`. The canvas backing-store size is derived from those grid dimensions (`cols * tileSize` x `rows * tileSize + hudHeight`) so the buffer stays an exact multiple of tiles; the leftover sub-tile logical pixels are background.

### HUD bar layout (logical px)
Reserve a fixed `hudHeight` at the bottom: 48 logical px (3 tile rows) normally, 88 logical px in the narrow-window touch layout (window width below 720 px). Layout inside the bar is computed once in `port.js` (`hudLayout`) and used for both drawing and hit-testing. HUD content drawn from the Elm payload:
- fuel and oxygen values as segmented gauges (filled vs empty cells) + numeric value,
- turn counter and status text,
- action buttons `N E S W SCAN` with enabled/disabled flags,
- queue slots showing queued action labels and empty slots up to `maxActions`,
- `UNDO` and `SUBMIT` buttons.

In the touch layout buttons are 24 logical px tall (48 CSS px tap targets), queue slots are 14x12 logical px, and buttons wrap onto a second row when the bar is too narrow. The whole HUD block is centred horizontally in the canvas. Buttons are plain rectangles with 1 px border and a filled background; disabled uses a muted palette. A built-in 5x7 bitmap font table embedded in `port.js` draws uppercase text; no font asset is loaded.

### Draw payload
Extend `DrawView` with:
- `logicalWidth`, `logicalHeight`, `hudHeight`, `tileSize`, `scale` (window-derived logical dimensions and the fixed pixel scale; JS still computes the CSS size from them),
- `hud : HudView` containing `fuel`, `oxygen`, `turn`, `status`, `queue : List String`, `maxActions`, `actions : List { label : String, enabled : Bool }`, `undoEnabled`, `submitEnabled`,
- `menu : Maybe MenuView` with `anchor : TilePos` (viewport tile) and `options : List { label : String, enabled : Bool }`, already filtered/ordered by Elm (Scan, Undo, Submit) so JS does not know game semantics,
- existing `tiles`, `interactive`, `borders`, `queuePath`, `hoverPath`, `target`.

Elm keeps `Model.viewport` (window size from the `viewportSize` port) and derives `pixelScale`, `logicalW = viewport.width // pixelScale`, `logicalH = viewport.height // pixelScale`, `cols`, `rows`, and the backing-store size `width = cols * tileSize`, `height = rows * tileSize + hudHeight`. `tileViewAt`, `viewportToWorld`, `worldToViewport`, and `drawView` use the world-area rows (`rows`, not including the HUD) so pointer-to-world mapping and the ship centre stay consistent. `port.js` hit-tests tiles against the world area only and scales the canvas to `width * scale` x `height * scale`.

### Menu placement and drawing
`port.js` draws the menu box beside `menu.anchor` tile, flipping left/right and clamping vertically inside the world area. `menuLayout` uses the same button sizing as the HUD (12 logical px tall normally, 24 logical px in the touch layout) with its own padding/gap. Elm keeps deciding when the menu opens/closes and which options are enabled.

### Input routing
`port.js` converts pointer events to logical canvas coordinates via `getBoundingClientRect()` and current CSS scale. On `pointermove`: if over a HUD control or HUD bar, send `tileHover null`; if over menu (when open) likewise; else map to world tile and send `tileHover`. On `click`: if over a HUD button send `hudAction <label>` (only when enabled; disabled buttons send nothing or a no-op message that Elm ignores); if over a menu option send `menuAction <label>`; else if over the world area send `tileTap`; clicks on the HUD bar outside controls do nothing. On `pointerleave` send `tileHover null`.

New ports: `hudAction : (String -> msg) -> Sub msg` and `menuAction : (String -> msg) -> Sub msg`. Elm maps strings to existing messages (`AddAction`, `RemoveAction`, `Submit`, `MenuScan`, `MenuUndo`). Alternatively a single `uiAction` port with an object — chosen two named ports for clarity. Input decoding stays thin in Elm; geometry stays in JS.

### Removing Elm DOM
`elm.json` drops `elm/html` and `rtfeldman/elm-css` (plus `elm/browser`, `elm/time`, `elm/url`, `elm/virtual-dom`, `robinheghan/murmur3`, `rtfeldman/elm-hex`); `elm-explorations/test`'s indirect deps (`elm/html`, `elm/time`, `elm/virtual-dom`) stay because the test package needs them. `main` becomes `Platform.worker` (no `Browser.document`): its virtual DOM diff patches `document.body` and would replace the canvas, so Elm mounts with no DOM at all and `port.js` owns the page. `view`, `viewMenu`, `menuPosition`, `menuButtonStyle`, `viewActionButton`, `canvasRect` port, `GotCanvasRect`, `CanvasRect`, `Model.canvas` are removed; `menuButtons` stays as the builder of the menu payload options. `index.html` removes `#app`, sets `html, body { margin:0; height:100%; overflow:hidden }`, adds the mobile viewport meta (`width=device-width, initial-scale=1, maximum-scale=1, user-scalable=no, viewport-fit=cover`) and `touch-action: none` / user-select off, and centers the canvas.

A `viewportSize` port (JS -> Elm) replaces `Browser.Dom.getViewport` and `Browser.Events.onResize`: `port.js` sends `{ width: window.innerWidth, height: window.innerHeight }` once at startup and on every `window.resize`.

### Resize
`port.js` sends the window size through the `viewportSize` port on startup and on `window.resize`; `Resize` updates `Model.viewport`, and `update` re-sends the draw payload, so the canvas re-lays out with the new logical dimensions and `port.js` sets the new CSS size. `port.js` recomputes the canvas rect on every pointer event via `getBoundingClientRect()`, so pointer mapping follows the new scale without an extra port.

## Risks / Trade-offs

- [Window size not a multiple of the pixel scale leaves a 1-2 px strip] -> canvas is centered over the dark background; acceptable and invisible in practice.
- [Resizing changes the grid size and may shift the world view] -> `viewportToWorld`/`worldToViewport` already use the current `cols`/`rows`, and `hovered`/`menu` are stored in world coordinates, so state survives resize.
- [Hit-testing geometry duplicated between drawing and input] -> single layout table in `port.js` used by both drawing and hit-testing.
- [Losing DOM accessibility/keyboard] -> explicitly out of scope; buttons remain large pixel targets.
- [Menu drawn in canvas may overlap HUD if anchor near bottom] -> clamp inside world area above HUD.
- [Elm tests rely on `gridSize`/viewport] -> update tests to window-derived logical dimensions; add tests for `gridSize`, `viewportToWorld`/`worldToViewport` round-trip, and HUD/menu payload fields.
- [Removing elm-css/html changes elm.json] -> run `devenv test` and build after dependency change.

## Migration Plan

Single-step change; no data migration. Rollback is reverting the commit.

## Open Questions

None.
