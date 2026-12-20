# Proposal

## Why

Playtesting feedback after the rocky debris pass: fuel and oxygen salvage tiles are the last resource tiles still drawn as flat coloured squares (`palette.fuel` / `palette.oxygen` in `src/port.js`), so they read like highlights rather than collectable objects and share the flat-square look that debris just lost. Fuel and oxygen are the logical next sprites.

## What Changes

- Oxygen salvage tiles are drawn as a pixel-art cluster of three gas bubbles (cyan tones, dark tile base, notched silhouette) instead of a flat cyan fill.
- Fuel salvage tiles are drawn as a pixel-art canister (amber tones, dark tile base, notched silhouette) instead of a flat amber fill. The canister is an explicit temporary stand-in until fuel becomes a transformed resource.
- Both sprites reuse the existing 16x16 tile-mask approach from debris (`drawMask` in `src/port.js`): a fixed single mask per resource, no coordinate-hashed variants.
- Out of scope: a station sprite (the station stays a flat fill); variants per resource; any change to tile kinds, salvage rules, pickup cues, or HUD gauges.

## Capabilities

### New Capabilities

### Modified Capabilities
- `canvas-hud`: the "Tile kinds are visually distinct" requirement is trimmed to one behavior and split into focused requirements; fuel and oxygen salvage tiles must be drawn as shaped pixel sprites (bubble cluster, canister) rather than flat fills, with debris rendering kept as its own requirement.

## Impact

- `src/port.js`: tile drawing for `fuel` and `oxygen` kinds (masks + tone colours); the now-unused `palette.fuel` / `palette.oxygen` flat colours are removed.
- No Elm changes expected (`TileView` already carries `kind` and `variant`).
- `tests/GameTest.elm`: no rule or payload shape changes expected; existing tile view tests keep passing.
