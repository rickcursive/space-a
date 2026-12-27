# Proposal

## Why

The world is infinite and seeded, but the view only shows a small window around the ship, so the player cannot see what they have already explored or where the station and known tiles are relative to each other. A persistent minimap and an on-demand full map give the player a fog-honest overview of the explored world without adding new game state or changing any rules.

## What Changes

- Add a persistent **minimap** in the world area: a fixed square patch of tiles around the ship/camera at a coarse scale, showing the same fog-of-war as the world (unseen tiles blank, known tiles by kind: empty, debris, fuel, oxygen, station), the ship position and the current view window. It is drawn on the canvas, always while the world is drawn, and does not change the HUD bar.
- Add a **full map overlay** opened from the minimap or the `M` key: the bounding box of all known tiles at a fixed logical cell size (scaled down to fit the world area when larger), with the same tile codes as the world, the ship marker and a close button. The world keeps rendering frozen behind a dim overlay.
- The map is a **pure view**: it reads `Model.known` plus the existing seed, station anchor, cleared and collected sets through one shared tile-code function, so world, minimap and map can never disagree. Fog is honest: the station is drawn on the map only where its footprint is in `known`, so after a station glide it leaves the map until the new footprint is discovered. No new persisted or saved state.
- **Open/close and gating**: tap the minimap or press `M` while playing to open the map; `M`, `Escape`, the close button or a tap outside the map closes it. The map opens only on the playing screen with no active dialogue and no turn executing; the tutorial lets the map be opened (read-only). The map closes on `startRun` and when the screen leaves playing.
- **Input**: taps on the minimap do not hover or tap world tiles; while the map overlay is open, pointer input goes to the map only (no world tile hover/tap, no HUD or ability actions), and the existing middle-button pan does not pan the world under the overlay.
- Minimap/map scale, narrow-layout dimensions, pan/zoom inside the map, a visited-trail overlay and pointer-driven map interaction are out of scope for this change.

## Capabilities

### New Capabilities

- `world-map`: fog-honest minimap and full map view derived from known tiles: what each shows, tile codes shared with the world, station visibility under fog, ship and view-window markers, open/close entry points, and gating on screen, dialogue and execution.

### Modified Capabilities

- `canvas-hud`: the world area also draws the minimap and the full map overlay on the canvas; pointer routing adds the minimap and map overlay regions (map-open click, map-close click, hover suppression over the minimap and while the map is open) and the keyboard shortcuts gain `M` / `Escape`; the HUD bar is unchanged.
- `tile-navigation`: pointer input requirement amended so pointing at or clicking the minimap, or anywhere while the full map overlay is open, does not set the hovered tile or commit a path.

## Impact

- `src/Main.elm`: `Model.mapOpen : Bool` (reset in `startRun`, cleared when the screen leaves playing, not saved); a shared fog-honest cell-code function extracted from `tileCodeAt` and reused by `tileString`, the minimap and the full map; `MinimapView` and `MapView` payloads on `FrameView` with layout (positions, cell size, bounds) computed in Elm; `KeyAction` handling for `"map"` and `"escape"`; map click/hover messages and gating.
- `src/port.js`: `keydown` maps `KeyM` to `"map"` and `Escape` to `"escape"`; pointer routing checks the minimap rectangle and, when the map overlay is open, routes clicks to close/inside map and suppresses tile hover/tap; draws the minimap and the map overlay in the pixel-art style, after the world and before/over the dim screen layer as appropriate; no `hudLayout` changes.
- `tests/GameTest.elm`: tests for the shared tile-code parity between world, minimap and full map, minimap bounds and markers, map bounds fitting, station visibility under fog after a glide, map open/close via key, minimap tap and close button, gating on dialogue/execution/screen, and input suppression while the map is open.
- `openspec/specs/world-map/spec.md` (new), `openspec/specs/canvas-hud/spec.md` and `openspec/specs/tile-navigation/spec.md`: synced on archive.
