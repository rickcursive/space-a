# Proposal

## Why

The HUD is currently a DOM overlay sitting on top of the canvas, which forces scrollbars, leaves part of the world hidden, and looks like a browser form rather than a retro cockpit. Presentation should live entirely on the canvas so Elm stays a pure state machine and the whole viewport is a single pixel-art surface.

## What Changes

- **BREAKING** (internal architecture): remove the `elm/html` and `rtfeldman/elm-css` presentation layer from Elm. `main` becomes a DOM-less `Platform.worker`; `view`, `viewMenu`, `menuPosition`, `menuButtonStyle`, `viewActionButton`, the `#app` div, and the `canvasRect` port are removed.
- One canvas fills the entire window, drawn as a low-resolution logical buffer sized from the window at an integer pixel scale (3 CSS px per logical px, or 2 CSS px below 720 px window width for a touch layout) and CSS-upscaled with `image-rendering: pixelated`; larger windows show more map instead of letterboxing. `html, body` get `overflow: hidden`; no scrollbars are ever shown.
- The HUD is drawn on the canvas as a bottom cockpit bar with a retro pixel look (bitmap font, segmented fuel/oxygen gauges, turn counter, status, action buttons, queue slots, Undo/Submit), reserving its height (48 logical px, or 88 logical px below 720 px window width) so the world grid is laid out in the remaining area.
- The tile action menu is drawn on the canvas beside its anchor tile, hit-tested like the HUD buttons.
- `port.js` becomes the whole presentation layer: it draws the world, overlays, HUD and menu from one rich Elm payload, and translates pointer events on HUD buttons, menu buttons, and tiles into semantic messages for Elm.
- No keyboard input in this change.

## Capabilities

### New Capabilities
- `canvas-hud`: the single full-window canvas presentation: viewport fill with no scrollbars, low-resolution logical buffer with pixelated upscaling, bottom cockpit HUD bar, and the Elm/JS boundary for drawing and pointer hit-testing.

### Modified Capabilities
- `tile-navigation`: the tile action menu is rendered on the canvas instead of a DOM overlay; disabled options keep a visually distinct pixel style; pointer input over HUD/menu areas is routed to those controls instead of being treated as tile taps or leaving the canvas.

## Impact

- `src/Main.elm`: `DrawView` payload extended with logical dimensions, scale, HUD and menu state; `view` and all `Html.Styled`/`Css` code removed; new incoming ports for HUD/menu actions and window size (`viewportSize`); `Resize`/`viewport` still feed the window size, from which the logical buffer, scale and world grid are derived.
- `src/port.js`: becomes the renderer and input router (logical buffer, bitmap font, HUD/menu drawing, hit boxes, pointer handling, `viewportSize` reporting).
- `index.html`: removes `#app`, sets `overflow: hidden`, adds a mobile viewport meta and `touch-action: none`, styles the canvas to fill the window.
- `elm.json`: drops `elm/browser`, `elm/html` and `rtfeldman/elm-css` direct dependencies (plus their unused indirect deps); keeps `elm/json` for ports.
- `tests/GameTest.elm`: existing logic tests unaffected; new tests for layout calculations (scale, HUD height, grid size, coordinate round-trip) and HUD/menu payload and label routing.
