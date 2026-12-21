# Proposal

## Why

The starting ring guarantee (one fuel, one oxygen, no debris) is silently
broken at runtime: the game reads tiles through `tileAtWithIndex`, which was
added as a fast path in the render-cost change and never got the ring branch
that `tileAt` and `tileAtWith` have. Three near-copies of the same tile rule
drifted, and tests only exercised the copies the game no longer uses. Players
therefore start with whatever `seededTile` rolls in the eight ring tiles — often
no oxygen at all — and can even see debris in the ring.

## What Changes

- Collapse the three tile lookups (`tileAt`, `tileAtWith`, `tileAtWithIndex`)
  into one rule: station, start tile, starting ring, corridor tile, then
  `seededTile`. The model, pure helpers and tests all resolve tiles through the
  same function so the ring override can never be skipped again.
- Keep the corridor lookup fast (dict-backed index) without keeping a second
  rule set: the single lookup takes the corridor index it needs, and the pure
  wrappers build it from `corridor seed`.
- Point the ring and tile-generation tests at the lookup the game actually uses
  (the model's lookup), so a missing branch fails a test.

No spec-level behavior changes: `world-grid` already requires the starting ring
to hold one fuel and one oxygen and no debris; this change makes the code obey
it. The change is marked `skip_specs: true`.

## Capabilities

### New Capabilities

(none)

### Modified Capabilities

(none — the existing `world-grid` requirements are unchanged; the
implementation is brought back into conformance)

## Impact

- `src/Main.elm`: `tileAt`, `tileAtWith`, `tileAtWithIndex` collapse into one
  resolver; `ringTileAt` / `startingRing` stay as the ring source of truth;
  call sites in `moveWithEvents`, `blocked`, `tileCodeAt` move to the single
  resolver.
- `tests/GameTest.elm`: ring tests and the `firstClear` / `firstTile` /
  `findDetour` fixtures resolve through the model-visible lookup; add a test
  that the model's own lookup yields the ring salvage for any seed.
- No changes to `src/port.js`, `elm.json`, or game rules/timings.
