# Design

## Context

See proposal.md - Why.

- `src/port.js` draws revealed tiles in a single loop (`view.tiles.forEach`, around line 623): `kind === "debris"` goes to `drawRock(x, y, t.variant)` (a 16x16 pixel mask with a dark base `palette.debris` and four tone colours, via `drawMask`); every other kind is a `fillRect(x, y, 15, 15)` in a flat `palette[kind]` colour (`fuel #e0a030`, `oxygen #3fb6d8`, `station #c8d4e8`, `empty #1b2233`).
- `TileView` already carries `kind` (`"fuel"`, `"oxygen"`) and `variant` (a rock variant hashed from the world coordinate in `tileViewAt`). No new Elm data is needed.
- Tiles are 16 logical px, drawn at 2x or 3x CSS scale. `drawMask` paints single logical pixels; masks are 16 rows of 16 characters, with a `colors` map keyed by character (`o` outline, `l` light, `m` mid, `d` dark).
- The HUD uses the same amber (`fuelFill #e0a030`) and cyan (`oxygenFill #3fb6d8`) for its fuel/O2 gauges, so those hues are already the resource identity language.

## Goals / Non-Goals

**Goals:**
- Fuel and oxygen salvage tiles read as distinct collectable objects, not flat highlight squares.
- Reuse the existing mask/drawMask machinery and palette family from debris; keep `port.js` a pure renderer with no Elm changes.

**Non-Goals:**
- A station sprite, resource variants by coordinate, animated sprites, or changes to salvage/tick rules or pickup cues.
- A long-term fuel identity (the canister is a temporary stand-in).

## Decisions

### Fixed single mask per resource, no coordinate variants
Each resource gets one 16x16 mask and one tone map. Debris needs variants because it is terrain drawn in large fields; salvage tiles are sparse pickups (~15% fuel, ~5% oxygen of tiles) and a single recognizable silhouette per resource matters more than variety.

- Alternative: index several masks by `variant` like debris. Rejected: extra art for little gain and it dilutes recognizability of a pickup.

### Oxygen: three-bubble gas cluster in cyan tones
Three round bubbles of different sizes (one large, two smaller) with a light highlight pixel top-left, mid tone body, dark shadow bottom-right, on the dark base. Distinct silhouette (round cluster) from the angular rock and the blocky canister.

### Fuel: amber canister (temporary stand-in)
A vertical canister: cap/neck on top, rectangular body with a horizontal band, light highlight on the left edge, mid body, dark shadow on the right, 1px outline, on the dark base. Chosen over a droplet (too Earth-generic) and a gas cloud/plasma mote (reads as O2 or as an effect) for readability; the canister is explicitly a stand-in until fuel becomes a transformed resource, and it lives behind a single named mask + tone map so swapping the art later is a local change.

### Colours
Reuse the resource hue families: fuel in amber tones derived from `#e0a030`, oxygen in cyan tones derived from `#3fb6d8`, both with the debris outline tone (`#1a2130`) and the dark tile base (`#0e141f`), so sprites sit on the same background as rocks and don't glow like overlays.

- Alternative: keep the flat palette colour as the base square and draw the glyph on top. Rejected: the square silhouette remains, which is what made debris look like a highlight.

### Drawing dispatch
Extend the tile loop in `port.js` to route `fuel` and `oxygen` kinds to new `drawFuel(x, y)` / `drawOxygen(x, y)` helpers that fill the dark base and `drawMask` the resource mask, keeping the existing `debris` branch and the flat fallback for `station`/`empty`.

## Risks / Trade-offs

- [16px art is muddy] -> Keep each sprite to 3 tones + outline, notched silhouette, and check in the dev server at 2x and 3x scale.
- [Canister may read as generic/out of place] -> Accepted temporary trade-off for readability; isolated in its own mask and tone map for an easy future swap.
- [Sprites may clash with path arrows or ship overlay] -> Sprites use the dark base and resource hues, not the overlay `#f4f8ff`/`#7fd8ff` family, and leave a 1px gap like other tiles.
