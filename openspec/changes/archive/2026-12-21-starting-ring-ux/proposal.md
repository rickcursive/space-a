# Proposal

## Why

The first turn of a run is blind: the ship starts with only its own tile and the
distant station visible, so the player has to spend an action to see what is
right next to them, and on some seeds the immediate ring holds no salvage at
all. The tile action menu also pops open on its own the moment a path is
committed, getting in the way of extending or editing the queue.

## What Changes

- The ship's initial surroundings (the eight tiles around the starting tile) are
  always pre-scanned at the start of a run, at no action cost.
- The eight starting-ring tiles are always cleared (no debris, no seeded
  salvage) and then exactly one fuel canister and one oxygen pickup are placed
  on two distinct ring tiles chosen deterministically from the seed.
- Committing a reachable tile no longer opens the tile action menu; the menu
  opens only when the player explicitly taps the queue-end tile again while it
  is closed. The old `Tile action menu at the queue end` requirement is
  replaced by `Tile action menu opens on explicit tap` and `Tile action menu
  presentation`.

## Capabilities

### New Capabilities

(none)

### Modified Capabilities

- `fog-of-war`: the starting observation now always reveals the eight tiles
  around the ship at run start.
- `world-grid`: tile generation guarantees the starting ring is empty except
  for exactly one fuel canister and one oxygen pickup.
- `tile-navigation`: the tile action menu no longer auto-opens when a path is
  committed; it opens only on an explicit tap of the queue-end tile.

## Impact

- `src/Main.elm`: `init` known set, tile generation (`tileAt` / `tileAtWith`),
  and `tapTile` menu handling.
- `tests/GameTest.elm`: fog, world-grid and tile-navigation tests, including
  the menu auto-open assertions and the known-debris outline test that relies on
  the current ring contents.
- No new dependencies, no changes to `src/port.js`.
