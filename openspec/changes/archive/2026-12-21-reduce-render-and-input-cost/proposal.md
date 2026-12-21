# Proposal

## Why

The game feels laggy: every pointer move and every animation frame rebuilds the
whole draw payload in Elm (312 tile records with per-tile corridor scans and
hashes) and repaints the entire canvas pixel by pixel, even when only the ship
or the HUD changed. A headless probe of the current build measured ~1.3-1.7 ms
of Elm + port-encode work per `tileHover` round-trip (before any real
rasterization), 1000-2200 `fillRect` calls and 450-900 `fillStyle` writes per
draw, and a full tile-grid redraw on every frame.

## What Changes

- Split the draw payload: `DrawView` becomes a cached `world` part (dimensions,
  camera fraction, compact tile grid) and a per-frame `frame` part (overlays,
  ship, cues, HUD, dialogue, menu, screens).
- Compact tile encoding: the tile grid is sent as one fixed-width string (two
  chars per tile: kind/visibility code plus rock variant) instead of a list of
  tile records; the renderer decodes it straight into the cached layer.
- Cached tile layer in `port.js`: the world tiles are rasterized into an
  offscreen canvas and re-rendered only when the world inputs (dimensions,
  camera fraction, tile string) change; each draw blits the layer and draws the
  interactive overlays, ship, cues, HUD, menu and screens on top.
- Elm view cost: reachability is computed once and only in interactive mode,
  corridor membership uses a prebuilt lookup instead of a linear scan, and
  opaque screens (title, help) skip building the world payload.

Postponed to a later change: `--optimize` build flag, JS hover dedupe / no-op
draw suppression, and pre-rendered sprite/glyph blitting.

## Capabilities

### New Capabilities

(none)

### Modified Capabilities

- `canvas-hud`: rendering gains a cached static tile layer reused across
  frames, and the draw payload is split into a static world part and a
  per-frame part; visible output stays unchanged.

## Impact

- `src/port.js`: draw pipeline split into cached tile layer and per-frame
  composite; layout functions read the frame payload.
- `src/Main.elm`: `DrawView` split into `WorldView`/`FrameView`, compact tile
  string builder replacing `TileView` records, `reachableBorders` reusing the
  reachability pass, corridor lookup dict on `Model`.
- `tests/GameTest.elm`: payload-shape updates (`view.frame.*`/`view.world.*`)
  and corridor lookup call sites; no rule changes.
- No new Elm or JS dependencies; `elm.json` and build scripts unchanged.
