# Design

## Context

See `proposal.md` for motivation and `specs/` for the behavior contract. Relevant current state:

- One Elm module `src/Main.elm` holds rules and state; `src/port.js` draws the canvas and routes pointer input through a single `hitButton` / layout path (`hudLayout`, `screenLayout`).
- The world is generated: `baseTileAt` (`src/Main.elm:672`) resolves a tile from the seed plus the `cleared` set and `mined` dict; `tileAtWithIndexAt` wraps it with `applyHits`. Nothing is stored per world tile except `cleared` and `mined`.
- Tiles render through a 2-char per-tile code (`cellCode`, `src/Main.elm:5968`): `0` unseen, `1` empty, `2` debris, `5` station (second char = quadrant), `6` mineable debris (second char = cycles), `7` ice (second char = cycles). `port.js:renderTileLayer` draws one cached tile layer; `drawMinimapTile` draws map cells from the same codes.
- The cockpit HUD draws a top row (fuel/O2/scrap/turn), an ability slot row, the queue row with Undo, and a round Submit button (`port.js:hudLayout`). Buttons send `hudAction` labels: `"Undo"`, `"Submit"`, or a digit.
- `hudMessage` (`src/Main.elm:5787`) maps HUD labels to messages. `keyAction` handles `"submit"`, `"map"`, `"escape"`, digits. The station screen is a separate `Screen` drawn as a panel with its own `StationLayout` and `screenLayout`.
- The station glide uses a bounded BFS (`stationGlidePath`, `src/Main.elm:4903`) where unseen tiles are passable and known debris clusters of 3+ connected tiles block.

## Goals / Non-Goals

**Goals:**
- Placed freighter parts are a first-class world state, on the same footing as `mined`/`cleared`, so every existing consumer (tile resolution, path finding, rendering, maps, save, station glide) sees them without a parallel system.
- Build mode is a variant of the playing HUD, not a new screen: same layout code, same hit-testing, same message route.
- Minimal new HUD surface: one `BUILD` control, one catalogue row, one placed counter, one `EXIT` control.

**Non-Goals:**
- No freighter validity/launch check, no part removal or movement, no part effects on the ship, no part inventory. (Specs reserve room for these later; the data model does not block them.)
- No new screen, no DOM elements, no new keyboard grammar beyond `B` and reusing digits/`Space`.

## Decisions

### Placed parts are a `Dict ( Int, Int ) PartKind` on the model and in the save

Mirror `mined : Dict ( Int, Int ) Int`. Each entry maps a tile key to a part kind (`Cockpit | Hull | Engine | Cargo`), stored in JSON as a three-element list `[x, y, kindId]` by `placedEncoder` and filtered back by `placedDecoder` (unknown kind ids are dropped). `baseTileAt` checks it after the station and `cleared` checks and before the ring/seed/corridor resolution:

```
station anchor tile -> Station
cleared set          -> Empty
placed dict          -> FreighterPart kind
start tile           -> Empty
ring/seed/corridor   -> existing rules
```

`applyHits` leaves a FreighterPart untouched (it is not mineable). This makes parts survive seed regeneration, corridor changes and mining untouched. Alternative rejected: storing parts as a `Set` of only their tile and deriving the kind from a separate map — two structures for one fact.

A new `Tile` constructor `FreighterPart PartKind` (or a single `FreighterPart` plus the kind lookup at render time) is needed so `blocksMovement`, `isMineableTile`, `tileCode` and the tile-string encoder all handle it in one place. Keeping the kind inside the `Tile` value avoids a second lookup in `cellCode`.

### One tile code `8` with a kind digit

`cellCode` returns `"8" ++ kindDigit` for a placed part (0 cockpit, 1 hull, 2 engine, 3 cargo). `renderTileLayer` and `drawMinimapTile` both switch on `"8"`. No new code for unseen vs known is needed: the existing `known` check wraps the whole branch already. `drawMinimapTile` marks the code with a small square in the part colour.

Part sprites: one 16x16 pixel mask per kind in the ship's red/cyan palette, following the `drawStation`/`drawIce` style. `drawFreighterPart(x, y, kindDigit, links)` takes the four orthogonal neighbour links (`n/e/s/w`) computed from the tile string in `renderTileLayer`: on a connected side it clamps the sprite sample inward past the rim band so adjacent parts fuse into one hull, and keeps a 1 px light/shadow panel bevel on merged seams. The same helper draws the build-mode hover preview (`buildPreviewAt` computes the preview tile and whether it is placeable; `port.js` draws the part dimmed with a cyan/red outline). The renderer invalidates the cached tile layer when the tile string changes (existing behaviour), so a placement refreshes the layer on the next `drawCmd`.

### Build mode is `buildMode : Bool` plus `armedPart : Maybe PartKind` plus `placedThisTurn : Int`

- `buildMode` is a `Model` flag, not a `Screen` variant, because the world stays live and the existing `ScreenPlaying` guards, save/tutorial logic and screen routing keep working unchanged.
- `armedPart : Maybe PartKind` is the builder counterpart of `armed : Maybe Action`. Entering build mode sets `armed = Nothing, hovered = Nothing`; leaving sets `armedPart = Nothing`.
- `placedThisTurn : Int` resets to 0 when the turn ends and when a run starts/restores. It is not persisted (derived from the turn, always 0 at rest).
- `canBuild` is a single predicate used by `BUILD` (enabled/disabled), the `B` key, and the entering path: `screen == ScreenPlaying && dialogue == Nothing && tutorial == Nothing && queue == [] && not (executing model) && not buildMode`. The tutorial check matches the existing slot gating that reads `model.tutorial == Nothing`.

### Build mode HUD lives in the existing `hudLayout`

The cockpit `HudView` gains flat build fields: `buildMode`, `buildEnabled` (from `canBuild`), `buildParts : List PartView` (`key, kind, price, armed, enabled`), and `placed` (placements this turn). `hudLayout` keeps the top row and Submit/queue positioning, and places a catalogue row in the slot row's place: four part controls sized for key digit, part icon, part name and scrap price, plus `EXIT` and a `placed k/N` text; the cockpit queue row gains the `BUILD` control. Button kinds: `"part:<kind>"`, `"build"` and `"exit"` reuse the existing `kind` dispatch in `port.js` and send labels through `hudAction`, mapped in `hudMessage` to `BuildToggle`, `ExitBuild` and `SelectPart`. The digit keys `1`-`4` keep going through `KeyAction`; in build mode they are routed to the matching part. `B` (sent as `KeyAction "build"`) toggles build mode. Hover preview: `hoverTile` runs in build mode too, and `buildPreviewAt` exposes `{ col, row, kind, ok }` to the renderer.

Alternatives rejected:
- A dedicated `ScreenBuilding` panel: would need its own layout, hit-testing branch, input-freeze rules and save-screen handling — much more surface for the same behavior.
- A popup part picker: extra modal state, and contradicts "player taps a tile" immediacy.

### Placement handler

`placePart pos` is a pure function used by `TileTap` while `buildMode` is on (the armed part kind is in `model.armedPart`, or by a `PlacePart pos` message from the tap route):

1. Resolve the viewport position to a world coordinate.
2. Reject if not in `known`, if it is a station tile (using the same station anchor as `cellCode`), if it equals `model.ship`, if `Dict.member key placed`, if `placedThisTurn >= actionLimit model`, or if `scrap < price`.
3. Adjacency: accept when `Dict.isEmpty placed`; otherwise require at least one orthogonally adjacent tile in `placed`.
4. Apply: insert into `placed`, subtract price, increment `placedThisTurn`, and keep the tile's `known` membership as it is (no reveal).

The checks live in `canPlaceAt model kind c`, which both `placePart` and the hover preview use, so preview and placement can never disagree. The tap handler in `gameCase` branches on `model.buildMode` before the existing `tapTile` path, so movement paths are never queued in build mode. A tap that fails any check changes nothing (no error message, matching the "taps that cannot be committed change nothing" rule).

`Submit` while `buildMode` goes through `submitBuild`: it runs the existing `submit` path (tick, turn advance, arrival/loss handling, `placedThisTurn` reset), then keeps `buildMode` true and restores `interactive` and the hovered tile when still playing, so the hover preview survives the turn.

### Station glide treats placed parts as blocked

`stationBlocked` (`src/Main.elm:4886`) is the single predicate the glide BFS uses for both frontier expansion and parent recording, so it is the one place to change: a tile is blocked when it is known and either holds a placed freighter part or is a known obstacle cluster of 3+. `clusterSize` keeps counting only seeded obstacles; the placed check is explicit because a single part is a 1-tile cluster. Blocking there keeps parts off both the path and the destination.

### Persistence

Add `placed : Dict ( Int, Int ) PartKind` to `SavedRun`, encoded as a list of `[x, y, kindId]` entries (`placedEncoder`) and decoded with `placedDecoder`, filtering to the four known kind ids so unknown values are ignored. The decoder defaults `placed` to `Dict.empty` when the field is missing (`JD.oneOf`). Bump `saveVersion` 4 → 5. Old saves fail the version check and are ignored by the existing tolerant-storage rule. Save triggers: `persistValue` gets a case for the placement message (save when `before.placed /= after.placed`) and Submit from build mode goes through the existing turn-end `Frame` save path (`before.exec /= Nothing && after.exec == Nothing`). `snapshot`, `restoreRun`, `fullSaveDecoder`, `encodeSave` and `seedOnly` all carry the new field, and the seed-only shortcut (turn 0) applies only when `placed` is empty so placements made before the first turn are not lost. `buildMode`, `armedPart` and `placedThisTurn` are transient and not saved.

### Rendering is verified manually

The freighter tile drawing (code `8` in `renderTileLayer`, `drawMinimapTile`, the neighbour-aware `drawFreighterPart`, the bevel and the hover preview) lives in `src/port.js`, which the Elm test suite does not execute. The Elm tests cover the tile-string side (code `8` plus kind digit, tile-string change on placement, minimap and full-map tile strings). The pixel drawing itself is checked by inspection and a browser check rather than an automated test.

## Risks / Trade-offs

- [Renderer cache staleness] The tile layer cache key in `port.js` already includes `world.tiles` (`src/port.js:2272`), so a placement that changes `cellCode` invalidates the layer on the next draw. Mitigation: issue `drawCmd` from the placement update and cover the tile-string change in tests.
- [Pathfinding regressions] `blocksMovement` now returns true for parts; every BFS that used it (move reachability, station glide, corridor walk) must behave. Mitigation: the placement handler rejects the ship tile, and tests cover a path routed around a part.
- [HUD height on narrow windows] The catalogue row is wider per control than an ability slot (sprite + price). Mitigation: reuse the existing wrap-onto-rows logic and add a narrower tier where the price is dropped from catalogue controls (the price stays visible in the station/planted feedback), plus a test that all controls stay inside the HUD bar at 2x/3x scale.
- [Save shape changes] Version bump invalidates existing saves. Mitigation: accepted; this is a dev project with tolerant reload and the change is versioned.
- [`tutorial == Nothing` gating] Build mode is disabled during the tutorial by the same check used for abilities; if the tutorial is later extended with a build step, that gate moves into the tutorial step table instead of being special-cased.
