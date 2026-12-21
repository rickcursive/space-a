# Design

## Context

See proposal.md - Why. Constraints from the current code (`src/Main.elm`,
`src/port.js`, `tests/GameTest.elm`):

- `port.js` draws the whole frame from one JSON-decoded `DrawView` on every
  `draw` port call: all visible tiles, overlays, cues, ship, HUD, menu, screen.
- `DrawView.tiles` is a list of 312 `{ col, row, kind, vis, variant }` records
  rebuilt in `drawView` on every draw; `tileViewAt` calls `corridorIndexIn`
  (linear scan of the corridor list) and `hash` per tile.
- `reachableCells` runs unconditionally in `drawView` and again inside
  `reachableBorders`.
- Layout and hit-testing in `port.js` read `view.width`, `view.height`,
  `view.tileSize`, `view.hudHeight`, `view.hud`, `view.menu`, `view.screen`,
  `view.dialogue` and the pointer handlers read `lastView`/`lastHud`/`lastMenu`.
- No new Elm dependencies; rules and model behavior stay compatible so existing
  tests keep passing, though the payload shape changes.

## Goals / Non-Goals

**Goals:**
- Stop re-encoding and re-rasterizing the static tile grid on every frame.
- Cut duplicate Elm work in `drawView` (reachability, corridor lookup).
- Keep visible output and input behavior identical.

**Non-Goals:**
- `--optimize` build flag (postponed to a later change).
- JS hover dedupe / no-op draw suppression (postponed).
- Pre-rendered sprite/glyph blitting (postponed).
- Changing game rules, timings, layout, sprites, font, or port signatures.
- Splitting `src/Main.elm` or `src/port.js` into modules.

## Decisions

### Split the draw payload into world and frame
`DrawView` becomes `{ world : WorldView, frame : FrameView }`.

- `WorldView` carries only what the tile layer depends on: `width`, `height`,
  `tileSize`, `camFracX`, `camFracY`, `tiles : String`.
- `FrameView` carries the per-frame state: `scale`, `hudHeight`, `hud`,
  `dialogue`, `menu`, `screen`, `interactive`, `borders`, `queuePath`,
  `hoverPath`, `target`, `shipX`, `shipY`, `shipHeading`, `thrusting`, `cue`,
  `executing`, `animating` (and the dimensions the layout helpers need, or they
  take `world` as well).

Alternative: keep one flat payload and diff it in JS — still JSON-encodes 312
tile records per frame; splitting removes that cost at the source.

### Compact tile string
Encode the grid row-major as two characters per tile: a kind/visibility code
(`0` unseen, `1` empty, `2` debris, `3` fuel, `4` oxygen, `5` station) followed
by the rock variant digit (`0`-`2`). `port.js` decodes it by index in the tile
loop. Fixed width, no per-tile objects, cheap to compare for cache validity.

Alternative: base64/bit-packed bytes — smaller but needs a decoder and gains
little at ~624 chars.

### Cached tile layer in `port.js`
Add an offscreen canvas sized to the world area (`width` x `height - hudHeight`
or full backing store). Before compositing, compare the world inputs
(`width`, `height`, `tileSize`, `camFracX`, `camFracY`, `tiles`) with the last
rendered values; on mismatch, clear the layer and re-render all visible tiles
(same draw functions as today, camera offset from `camFrac`). Then every draw
blits the layer and paints overlays (`borders`, `queuePath`, `hoverPath`,
`target`), cue, ship/thruster, salvage ghost, HUD/dialogue, tile menu and
screens on the main canvas in the existing order.

Alternative: cache tiles plus overlays — overlays change on hover and queue
edits; keeping them per-frame means overlay changes never invalidate the tile
layer.

### Single lazy reachability pass
Compute `reachableCells` once in `drawView`, only when `model.interactive` is
true, and pass the result into `reachableBorders` (signature takes the
`Parents` dict instead of recomputing). Non-interactive frames (all execution
frames) skip the BFS.

### Corridor lookup without linear scan
Build `corridorIndex : Dict ( Int, Int ) Int` from `corridorPath` in `init`
and store it on `Model`; use it in `blocked`, `tileViewAt`, `moveWithEvents`
and any `corridorIndexIn` call site that has the model. Keep
`tileAtWith : List Coord -> Seed -> Coord -> Tile` and `corridorIndexIn` for
tests and pure callers; behavior is identical.

### Opaque screens skip the world payload
On `ScreenTitle` and `ScreenHelp`, `port.js` paints an opaque background over
the whole canvas, so `drawView` emits an empty tile string for the world part
(keeping `width`/`height` for the screen layout); the result screen keeps the
frozen world.

## Risks / Trade-offs

- [Test churn from the payload split] → update `tests/GameTest.elm` references
  (`view.tiles` → `view.world.tiles` decoded or string length; `view.hud`,
  `view.borders`, `view.camFracY`, `view.cue`, `view.target`, `view.screen`
  → `view.frame.*`); keep assertions on visible behavior, not record shape
  where possible.
- [Cached tile layer goes stale] → compare every world input (`width`,
  `height`, `tileSize`, `camFracX`, `camFracY`, `tiles`) before reusing; on
  mismatch re-render the layer.
- [Layout/hit-test helpers lose flat fields] → pass `world` + `frame` (or the
  needed dims) to `hudLayout`, `screenLayout`, `menuLayout`, `tileAtLogical`;
  keep `lastWorld`/`lastFrame` for pointer handling.
- [Corridor dict adds a model field] → filled in `init` (and `startRun` via
  `init`); tests that build models with record updates from `init` keep
  working.
- [Tile string code collisions] → one fixed code table shared in comments
  between `Main.elm` and `port.js`; unknown codes fall back to empty.

## Migration Plan

Land as one change in the worktree branch: Elm payload split and view-cost
edits, `port.js` cached layer, test updates. Rollback is reverting the commit;
no persisted state or data migration.
