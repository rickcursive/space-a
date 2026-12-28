# Design

## Context

See proposal.md - Why.

Today the renderer receives, per mineable tile, the raw remaining cycle count in the second char of the tile string pair (`cellCode` in `src/Main.elm`). On an unhit tile that count equals its initial cycles (2-5), while a hit tile shows how many remain (1-4); the renderer cannot tell an untouched 2-cycle tile (`62`) from a tile with 2 hits left, and `drawMineableDebris` / `drawIce` in `src/port.js` draw the same intact sprite for every count above 1 (a small crack appears only at `cycles <= 1`). So there are effectively 2 drawn states per kind (intact, cracked at 1).

Constraints from the codebase:

- Tiles are 16x16 logical px drawn from 16x16 string masks through `drawMask(mask, colors, x, y)` with an `o/l/m/d` tone map (outline, light, mid, dark); sprites are hand-drawn masks, not scaled images.
- `src/Main.elm` owns the rules: `initialCycles seed c tile` (2-5), `hitsOn hits c`, `remainingCycles`. The tile string is two chars per visible tile and is consumed by `renderTileLayer` for the world and by `drawMinimapTile` for the minimap/map (which only reads the first char).
- Existing tile-string tests (`tests/GameTest.elm:4211`, `430`) only decode the digit as `String.toInt` for the variant-stability test; they do not depend on mineable tiles' second digit.
- The `mined` hit map is already in the model and in `SavedRun`, so the state digit can be recomputed for existing saves without a version bump.

## Goals / Non-Goals

**Goals:**

- Make Elm the single place that decides a mineable tile's visual state (`0` intact, `1`-`4` remaining hits).
- Draw the intact sprite for every unhit tile regardless of durability.
- Provide four hand-drawn damaged sprites per mineable kind (debris, ice), visibly shrinking/shredding as the remaining count drops.

**Non-Goals:**

- No change to durability rolls, yield rolls, tank caps or save format.
- No per-state sprite on the minimap/full map.
- No animation on hit (the laser cue already covers feedback); the sprite simply swaps to the new state.

## Decisions

- **Encode the visual state in the tile string's second digit.** Change `cellCode`'s mineable branch: if `hitsOn model.mined c == 0` send `0`, else `String.fromInt (remainingCycles model.seed model.mined c tile)` (which is 1-4 while the tile exists, since `applyHits` resolves 0 remaining to `Empty`). This keeps the two-char payload and avoids adding a new field; the renderer becomes a pure lookup on the digit. Alternative: send `remainingCycles` and a separate "hit" flag. Rejected: a third char per tile breaks the fixed 2-char stride and all slicing tests for no benefit.
- **Five masks per kind, keyed by state.** State `0` uses the current intact mask (debris keeps its three `rockMasks` variants via the column/row hash, ice its single mask). States `1`-`4` each get one hand-drawn 16x16 mask per kind (`damagedDebrisMasks[1..4]` plus a matching gold seam overlay `damagedOreMasks[1..4]`, `damagedIceMasks[1..4]`), keyed by remaining hits: state `4` is a lightly chipped shell, state `1` a small remnant, so fewer remaining hits mean fewer filled pixels. Because the four hit states do not vary by variant, one mask each is enough (3 intact debris variants + 4 damaged debris + 1 intact ice + 4 damaged ice = 12 masks).
- **Draw from an opaque spec, not scaling.** Each damaged mask is authored as its own pixel layout so the silhouette genuinely breaks apart (missing corners, split crystal shards, a gap to the dark base `palette.debris`), instead of downscaling `rockMasks`/`iceMask` which would blur the pixel grid and keep the same outline. The dark base fill (`palette.debris`, 15x15) stays behind every state so holes read as mined-out rock, not as background tile.
- **Renderer signature.** `drawMineableDebris(x, y, variant, state)` and `drawIce(x, y, state)` where `state` is the digit `0`-`4`; state `0` draws the intact sprite, `1`-`4` index the damaged mask. `renderTileLayer` passes `second` unchanged.

## Risks / Trade-offs

- [Damaged debris could be confused with non-mineable debris or empty space] -> Every damaged mask keeps the gold seam (debris) or cyan crystal tone (ice); a check in review compares the four states side by side on the dark base.
- [Tile layer cache shows stale sprites after a hit] -> The cache key already includes the full `world.tiles` string; hitting a tile changes its state digit, so the key changes and the layer re-renders. No extra work needed.
- [Existing tests asserting the old `remainingCycles` digit] -> No test asserts a mineable tile's cycle digit today (the variant-stability test reads a non-mineable debris tile's digit as `String.toInt`); new encoding tests are added in `tests/GameTest.elm`.
