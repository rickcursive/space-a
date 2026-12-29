# Design

## Context

See proposal.md - Why. Current state: `src/Main.elm` owns `PartKind`, `partTileDigit`/`partTileFromDigit` (hex digit = `rot * 4 + kindIndex`), `canPlaceAt` and `adjacentToPart` (any adjacent `placed` entry accepts the tap). `src/port.js` owns `freighterMasks`, `drawFreighterPart(x, y, kindDigit, links, rot)` (inverse-rotates mask coords, clamps the rim using screen-space `links` in the mask frame — the bug), `renderTileLayer` (links from any adjacent `"8"` tile) and the build preview (`bpLinks` from any adjacent `"8"` tile). The Elm suite does not run `port.js`, so renderer behavior is browser-verified.

## Goals / Non-Goals

**Goals:**
- Port table per kind, rotated with the part, defined once in Elm and mirrored in the renderer.
- Placement rule is port-aware and testable in Elm.
- Fusion clamp and bevel applied in screen space on mutual port seams only.

**Non-Goals:**
- No tile-string or save format change.
- No re-validation of parts already placed in older saves; they keep rendering, and their mutual-port seams are computed from their stored kind and rotation.
- No new HUD controls or preview fields beyond what the preview already receives.

## Decisions

### Port table and rotation helper in Elm
A bitmask `partPorts : PartKind -> Int` with bits N=1, E=2, S=4, W=8 at north rotation: Hull = 15, Cargo = 15, Cockpit = E|W|S = 14, Engine = N|E|W = 11. `rotatePorts rot mask` rotates clockwise by `modBy 4 rot` (bit N -> E -> S -> W). Helpers: `portsAt : PartKind -> Int -> Int` and a single `portOn : PartKind -> Int -> Coord -> Bool` taking the screen delta of the neighbour. One table, one rotation function; the renderer can mirror the same 4 numbers.

### Placement rule: every shared edge must be a mutual port seam
`adjacentToPart model kind rot c` is replaced by `portsConnect : Model -> PartKind -> Int -> Coord -> Bool`: true iff the tile has at least one orthogonal placed neighbour and, for every placed orthogonal neighbour `n`, the new part has a port on the side of `n` AND that neighbour's stored kind+rot has a port on the side of `c`. `canPlaceAt` keeps its other conditions and uses `portsConnect`. Every shared edge with an existing neighbour is therefore checked, matching the spec's "every shared edge must connect" case. Alternative rejected: accepting when at least one seam connects — leaves ambiguous rim edges and a weaker graph invariant.

Rotation passed in is `model.buildRot` (preview) and the same value stored at placement, so the preview's `ok` and the placement agree by construction.

### Renderer links are mutual port seams
`renderTileLayer` computes for each `8` tile its screen-side port mask from its own kind + rot (`partValue % 4`, `Math.floor(partValue / 4)`), then a side is linked iff this tile's port mask has that bit AND the neighbour tile is `8` AND the neighbour's rotated port mask has the opposite bit. Preview links are the same test against the neighbours' decoded masks and the preview's `bp.kind` and `bp.rot`. `bpLinks` currently assumes an armed Hull (all sides); it must use the armed kind's mask or a preview would fuse across a Cockpit nose.

### Fusion clamp in screen space, before sampling
In `drawFreighterPart`, compute screen-side links first, then map the screen `(r, c)` to mask `(sr, sc)` with the inverse rotation and derive the clamp from the screen side: a mutual seam on screen north/south clamps `r` toward the mask row that maps to screen row 0/15, not `sr` toward the mask row 0/15. Concretely: clamp `r` with `L.n`/`L.s` and `c` with `L.w`/`L.e` in screen coordinates *after* the rotation lookup (a rotated sample is a pure function of `(r, c)`, so clamping screen coords and then inverse-rotating, or inverse-rotating and clamping the equivalent screen edge, are the same mapping — pick one and keep a single, commented code path). The existing bevel (`r === 0 && L.n`, ...) and the top-left lighting reclassification are already screen-space and stay as they are.

### No renderer-side port table duplication in Elm's mirror sense
The bit values live in `src/port.js` as a small `freighterPorts = { 0: 14, 1: 15, 2: 11, 3: 15 }` object (indexed like `freighterMasks`), with a `rotateMask` helper; Elm's `partPorts` is the single source *of the rule* for tests and placement. Keeping both in sync is covered by a renderer mirror test only in the browser (the Elm suite cannot execute `port.js`), so the numbers carry a comment pointing at `partPorts` in `src/Main.elm`.

## Risks / Trade-offs

- **Existing tests assume free adjacency** → run `devenv test` first; the tests that place a second part (the adjacency test at `tests/GameTest.elm:9894`, the budget tests, the save test that places Engine after nothing, etc.) use Hull or first-part placements, so most still pass; any that place a Cockpit/Engine next to a placed part need a rotation or a Hull. Fix the failures as part of the change.
- **Rotated clamp regression** → the clamp reorder is the exact bug being fixed; verify in the browser that a Cockpit placed east fused to a Hull west shows the seam on the correct screen side, and that every non-port side keeps its rounded rim.
- **Old saves** → parts placed under the old free-adjacency rule may now sit with closed seams; they still draw with rims on those sides (no re-validation), which is consistent with "rotation decides ports".
- **Preview links** → the preview already draws dim; a wrong port mask there shows as a wrong seam before placement. Keep the preview and the placed-part link math in one shared helper to avoid drift.
