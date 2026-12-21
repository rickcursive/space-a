# Design

## Context

See `proposal.md` - Why. Current state in `src/Main.elm`:

- Three tile resolvers exist, each a slightly different copy of the same rule:
  - `tileAt : Seed -> Coord -> Tile` (line 255) — station, start, ring,
    corridor via `corridor seed` (list scan), `seededTile`.
  - `tileAtWith : List Coord -> Seed -> Coord -> Tile` (line 276) — same, but
    takes the corridor list so tests can pass a fixed path.
  - `tileAtWithIndex : Dict ( Int, Int ) Int -> Seed -> Coord -> Tile`
    (line 359) — added by `9b25ec8` as a fast path; station, start, corridor
    via dict, `seededTile`. **It has no ring branch.**
- Runtime call sites use only `tileAtWithIndex`: `moveWithEvents` (line 981),
  `blocked` (line 1620), `tileCodeAt` (line 2219). The model stores
  `corridorIndex` and `corridorPath`; it does not need `tileAt`/`tileAtWith`.
- Tests call `tileAt` and `tileAtWith` directly (ring tests lines 53-176, tile
  and fixture helpers lines 260-286, 447, 2773-2856), which is why the missing
  ring branch went unnoticed.
- `startingRing` / `ringTileAt` / `ringCells` / `ringSalvageIndices` are the
  ring source of truth and are correct; `seededTile` and `corridorTile` are
  shared by all three resolvers.

## Goals / Non-Goals

**Goals:**
- One tile resolution rule in the codebase, so the ring override is applied
  everywhere the game looks at a tile.
- Keep the dict-backed corridor lookup (no regression to the render-cost work).
- Tests exercise the same resolver the model uses.

**Non-Goals:**
- No change to ring contents, seed hashing, corridor generation, scheduled
  salvage, or resource rules.
- No change to `src/port.js`, the draw payload, or tile string encoding.
- No new module or file; `src/Main.elm` stays the single module.

## Decisions

### One resolver: `tileAtWithIndex`
Make `tileAtWithIndex : Dict ( Int, Int ) Int -> Seed -> Coord -> Tile` the
only rule (corridor length from `Dict.size index`), with the ring check
inserted before the corridor lookup:

```
station -> start -> ringTileAt -> corridor (dict) -> seededTile
```

`tileAt` and `tileAtWith` become thin wrappers that build the index from their
path/seed and call `tileAtWithIndex`:

- `tileAtWith path seed c = tileAtWithIndex (indexOf path) seed c`
- `tileAt seed c = tileAtWith (corridor seed) seed c`

Alternatives:
- *Add the ring branch to `tileAtWithIndex` and keep three copies* — smallest
  diff, but keeps the drift trap that caused the bug; the next branch added to
  one copy can be missed again.
- *Drop `tileAt`/`tileAtWith` and rewrite all tests to use the index* — single
  rule, but churns many test call sites (`tileAtWith path seed c` is used ~20
  times as a fixture builder) for no behavioral gain. Thin wrappers keep tests
  readable while guaranteeing they hit the same rule.

### Index length from the dict
`corridorTile` needs the corridor length for `scheduledAt`. `tileAtWithIndex`
currently computes `max 0 (Dict.size index - 1)`, which matches
`List.length path - 1` for any path built by `corridor seed` or
`corridorBetween`. Keep that and document it; no extra parameter.

### Ring check stays in the shared resolver
`ringTileAt seed c` already returns `Just Empty` for non-salvage ring cells and
`Nothing` outside the ring. Insert it after the start-tile check and before the
corridor dict lookup, matching `tileAt`/`tileAtWith`. Corridor salvage is
never scheduled on ring cells (`scheduledAt` starts at position 7), so the ring
always wins where they overlap, as the spec requires.

### Tests target the model's resolver
Add a test that builds `init seed` and checks the eight ring cells through the
same function the model uses (`tileAtWithIndex m.corridorIndex m.seed`): exactly
one fuel, one oxygen, no debris, all passable, for a spread of seeds. Keep the
existing `tileAt`/`tileAtWith` ring tests as wrapper-level checks; they now
exercise the same underlying rule.

## Risks / Trade-offs

- **Behavior change at runtime (intended)**: ring tiles that used to resolve
  through `seededTile` now resolve to the stocked ring. Some existing test
  fixtures that assumed a seeded tile inside the ring may flip; the known
  fixture comments (`seed 37 (1,0)`, detour search) are already outside the
  ring after `starting-ring-ux`, but re-run `devenv test` and fix any fixture
  that probes a ring cell.
- **Duplicate index construction in pure helpers**: `tileAt`/`tileAtWith` build
  a dict per call. They are used by tests and fixtures, not hot paths; runtime
  uses the model's cached `corridorIndex`. Acceptable.
- **`Dict.size` as length**: relies on the corridor being a simple path (no
  duplicate coordinates), already required by `world-grid` and tested.
- **No spec delta**: the fix restores conformance with the existing
  `world-grid` ring requirement; `skip_specs: true` records that deliberately.

## Migration Plan

Single commit on the worktree: edit `src/Main.elm`, update/extend
`tests/GameTest.elm`, verify with `devenv test` and
`devenv shell --no-tui -- build`. Rollback is reverting the commit; no
persisted state.
