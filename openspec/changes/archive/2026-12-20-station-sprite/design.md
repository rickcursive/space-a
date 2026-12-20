# Design

## Context

See proposal.md - Why.

- `src/port.js` draws revealed tiles in one loop (`view.tiles.forEach`): `debris` goes to `drawRock(x, y, t.variant)`, `oxygen` to `drawOxygen(x, y)`, `fuel` to `drawFuel(x, y)`; everything else is a flat `fillRect(x, y, s - 1, s - 1)` in `palette[kind]` (`station #c8d4e8`, `empty #1b2233`).
- `drawRock`, `drawOxygen` and `drawFuel` each fill the dark tile base (`palette.debris`) and `drawMask` a 16x16 mask with an `o`/`l`/`m`/`d` tone map (outline, light, mid, dark).
- `TileView` already carries `kind` (`"station"` from `kindName`); the station is a single fixed tile (`stationCoord = start + (3,0)`) and is always revealed at start. No Elm data is needed.
- The ship (light hull `#e8eef7`, cyan canopy `#7fd8ff`, red stripe) is drawn after the tiles with no base fill, so it sits directly over the station when docked. Path arrows (`#f4f8ff`, `#7fd8ff`) and the target outline can also overlay the tile.
- The old flat station `#c8d4e8` is close to the ship hull, which is what makes the goal tile blend into the docked rocket.

## Goals / Non-Goals

**Goals:**
- Station reads as a distinct place sprite on the same dark base + outline language as the other tiles.
- Cooler blue-grey tones than the old flat fill so the warm-white ship hull and red stripe stay readable over it.
- Pure `port.js` change, reusing the existing mask/drawMask machinery.

**Non-Goals:**
- Animated station (beacon blink, window lights), docking animation, or a docking cue.
- Coordinate variants: there is one station, so one mask (same decision as fuel/oxygen).
- Any change to station placement, docking win rules, reachability, fog, HUD or queue.

## Decisions

### Wheel/ring station silhouette
An octagonal ring (outer outline, lit top-left, mid, shadow bottom-right, inner outline) around a small central hub joined by four cardinal spokes, on the dark tile base. Chosen over a solar-panel satellite (reads as satellite) and a dock platform + beacon (weakest station read): the ring is the strongest "space station" silhouette at 16px, and the ring and spokes stay visible around the docked rocket covering the hub.

### Single fixed mask, no coordinate variants
One 16x16 `stationMask` and one `stationColors` tone map. Debris needs variants because it is terrain in fields; the station is a unique landmark where one recognizable silhouette matters more than variety.

### Palette
Tone map derived from the station's cool blue-grey family, not the ship's: outline `#1a2130` (same as rocks), light `#dce6f5`, mid `#a8b4d0`, dark `#6f7f9c`; base `palette.debris`. This keeps the station in the existing 4-tone `o/l/m/d` pattern and clearly below the ship hull's near-white, so the docked rocket reads against it. No new hue families.

### Drawing dispatch
Add `drawStation(x, y)` (dark base fill + `drawMask(stationMask, stationColors, x, y)`) and route `t.kind === "station"` to it in the tile loop; remove `palette.station` so the flat fallback serves only `empty`.

## Risks / Trade-offs

- [16px ring reads muddy] -> Keep the mask to 3 tones + outline, notched corners, and check it in the dev server at 2x and 3x scale.
- [Docked ship hides the hub] -> Accepted: the ring and spokes remain visible around the rocket, which still reads as a station; the win state also has HUD status text.
- [Sprite clashes with path arrows / target outline over the station] -> The station uses the dark base and blue-grey tones, not the overlay `#f4f8ff`/`#7fd8ff` family, and leaves the 1px tile gap like the other sprites.
