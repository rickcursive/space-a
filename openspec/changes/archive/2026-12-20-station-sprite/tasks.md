# Tasks

## 1. Station sprite in the renderer

- [x] 1.1 In `src/port.js`, add a 16x16 `stationMask` (octagonal ring: outer `o` edge, `l`/`m`/`d` ring body shaded from top-left to bottom-right, inner `o` edge; 4x4 hub with `o` border; 2px N/S/E/W spokes; empty corners) and a `stationColors` tone map (`o #1a2130`, `l #dce6f5`, `m #a8b4d0`, `d #6f7f9c`), and add `drawStation(x, y)` that fills `palette.debris` and `drawMask`s the mask
- [x] 1.2 Route `t.kind === "station"` to `drawStation(x, y)` in the tile loop and remove `palette.station` so the flat fallback serves only `empty`; verify `empty` is the only flat-filled tile kind left
- [ ] 1.3 Verify the station sprite is clearly distinguishable from empty space, debris, fuel, oxygen, path arrows, the target outline and the ship hull, and that the docked ship stays readable over it, at 2x and 3x scale in `devenv shell --no-tui -- dev`

## 2. Integration checks

- [x] 2.1 Run `devenv shell --no-tui -- build` and `devenv test` and verify both pass with no Elm or test changes
