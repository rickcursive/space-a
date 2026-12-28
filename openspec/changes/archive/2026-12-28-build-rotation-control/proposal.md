# Proposal

## Why

The freighter build menu shows placeholder HUD icons and places every part in one fixed orientation, so the player cannot choose how a part faces or verify what will be placed. The fix is a single global rotation control in the builder HUD and real world-sprite previews in the catalogue.

## What Changes

- The builder HUD part-catalogue controls show the part's actual 16x16 world sprite at real size (rotated to the current build rotation) instead of the 9x9 placeholder icons; the part-name text is removed, keeping the key digit, the sprite and the scrap price.
- A new icon-only rotate control (rotate-arrow) is added to the builder HUD, placed next to the `SUBMIT` button, active only in build mode. Activating it (or pressing `R`) advances the build rotation by 90 degrees, cycling N -> E -> S -> W -> N.
- Rotation is global to build mode: one rotation value applies to every part kind; the catalogue sprites and the world hover preview both show the current rotation.
- A placed part stores the rotation it was placed with; later rotate presses do not change already placed parts.
- Placed parts are serialised with their rotation (save version bump) and encoded in the tile string with a rotation digit after the kind digit (`8K` -> `8KR`).
- Freighter part rendering applies the stored rotation while keeping light coming from the top-left.

Out of scope: per-part rotations, multiple visual variants/skins per part kind, a modal part picker.

## Capabilities

### New Capabilities

### Modified Capabilities

- `freighter-build`: builder HUD catalogue controls show real rotated sprites without names; new rotate control next to SUBMIT; placement carries a global rotation into placed parts, hover preview and rendering; tile encoding carries rotation.
- `state-persistence`: a saved placed freighter part also keeps the rotation it was placed with.

## Impact

- `src/Main.elm`: model gains a build rotation and placed parts gain a rotation; `PartView`/`BuildPreviewView` carry rotation; new rotate message; `placePart`, `canPlaceAt` unchanged in rules; tile code, save encoder/decoder and version bump; `R` key mapping.
- `src/port.js`: builder HUD layout (catalogue control width, rotate button beside SUBMIT, narrow-window wrapping); part control drawing (sprite + price, no name; rotate button icon); `drawFreighterPart` rotation with preserved top-left shading; tile-layer and build-preview rotation decode.
- `tests/GameTest.elm`: freighter-build tests for rotation state, catalogue view, tile code, save round-trip and rotate control.
