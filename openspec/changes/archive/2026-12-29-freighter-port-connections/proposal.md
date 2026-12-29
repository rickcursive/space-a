# Proposal

## Why

Freighter parts rotate visually, but their connections do not respect that rotation: every orthogonal neighbour is treated as connected, so a Cockpit's nose or an Engine's exhaust can fuse into another part as if it were hull plating, and the fusion clamp is applied in the unrotated mask frame so connected seams keep a rim on rotated parts. Each part kind should expose real connection ports and only connect on the sides its rotation exposes.

## What Changes

- Each freighter part kind exposes connection ports on specific sides of its unrotated sprite: Hull and Cargo on all four sides, Cockpit on three sides (east, west and south — the north nose face is closed), Engine on three sides (north, east and west — the south exhaust face is closed). Rotation turns the ports with the part.
- Placement is orientation-aware: a later part is still placed only orthogonally adjacent to an existing part, and every already-placed orthogonal neighbour must share a mutual port with the new part on the shared edge. A tile that touches a placed part only through closed sides is rejected.
- Fusion happens only on a mutual port seam: two adjacent parts fuse when both have a port on the shared screen side; a shared edge without facing ports keeps the rounded rim on both parts.
- The hover preview follows the same rule: it draws its ports at the build rotation and fuses only with neighbours that face a matching port.
- The fusion clamp is applied in screen space (a connected seam is stretched on the screen side the seam lies on), so rotated parts fuse on their actual connecting sides.
- Out of scope: changing placed-part adjacency rules for existing saves (old arrangements keep their data; only drawing and new placements follow ports), new tile characters, save version bump, per-part rotations.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `freighter-build`: part kinds gain connection ports that turn with rotation; the adjacency graph check requires mutual ports on every shared edge with an already-placed part; connecting parts fuse only on mutual port seams (including the hover preview).

## Impact

- `src/Main.elm`: per-kind port table and rotation helper; `canPlaceAt` / `adjacentToPart` become port-aware; port bits exposed where the preview needs them.
- `src/port.js`: mirrored port table; `drawFreighterPart` clamps the fusion rim in screen space and takes mutual-port links; world tile layer and build preview compute links from facing ports of both neighbours (kind and rotation decoded from the tile string).
- `tests/GameTest.elm`: port table and rotation tests; port-aware placement tests (accepted and rejected orientations, mixed neighbours); existing placement tests adjusted where they rely on free adjacency.
- `openspec/specs/freighter-build/spec.md`: synced on archive.
- No save format change: placed parts already store kind and rotation.
