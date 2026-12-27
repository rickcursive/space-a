# Proposal

## Why

The first undock glides the station across 32 tiles over about 5 seconds, but most of that route is under the fog of war: the player sees the station vanish into unseen tiles and waits for a long animation of nothing. Animation time should be spent only where something can actually be seen.

## What Changes

- A station glide SHALL animate only through the part of its route that is visible. A glide position is visible when any of the four footprint tiles at that position is visited (known).
- The glide ends as soon as the station leaves the last visible position on its route. It keeps its normal per-tile beat at that last visible position, then finishes immediately: the station is already settled on its destination anchor and the remaining steps are skipped.
- Visible -> fog -> visible -> fog routes still play through the later visible stretch, because the last visible position is the one before the final fog stretch.
- When every position on the route is visible the glide plays in full exactly as today. When no position beyond the start is visible the glide ends after its first beat.
- Skipped steps change nothing else: the destination, `stationAnchor`, cleared footprint, fog knowledge, saves, the frozen input window and the absence of resource/tick costs are unchanged (`stationAnchor` is already set to the destination when the glide starts).
- The ship is always visible, so ship turn animations, execution phases and their cues (bump, scan, salvage, stall, tick) are unchanged.

## Capabilities

### New Capabilities

- (none)

### Modified Capabilities

- `station-hub`: the "First undock glides the station away" requirement gains the fog-aware glide end rule (a position is visible when any of its four footprint tiles is visited; the glide animates to the last visible position and ends when it would leave it).
- `fog-of-war`: adds a requirement that the station glide is not animated across unseen positions: it may only be animated over visible positions, and its final settled footprint adds no tile to the visited set.

## Impact

- `src/Main.elm`: the `Glide` state and `advanceGlide`/`stationVisualAnchor` derive the animated span from the route and `model.known`; the destination anchor, `cleared`, saves and `executing` semantics stay as they are.
- `tests/GameTest.elm`: glide tests for a route with fog after the last visible position (early end), a visible-fog-visible-fog route (ends at the last visible position), and a fully visible route (full duration).
- `openspec/specs/station-hub/spec.md` and `openspec/specs/fog-of-war/spec.md`: synced on archive.
- `src/port.js`: no change.
