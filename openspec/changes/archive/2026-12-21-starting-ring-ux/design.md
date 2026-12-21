# Design

## Context

See `proposal.md` - Why. The relevant current state in `src/Main.elm`:

- `init` sets `known = { startCoord, stationCoord }`; a `Scan` action adds the
  eight-neighbour ring (`neighbours`) to `known`.
- Tile content is a pure function of the seed and coordinate: `tileAtWith path
  seed c` resolves the station, the start tile, corridor tiles (with scheduled
  salvage) and otherwise `seededTile`. The model always uses `tileAtWith` with
  `model.corridorPath`; tests use both `tileAt` and `tileAtWith`.
- `tapTile` appends a path on commit and then sets `menu = Just anchor`. The
  "tap queue-end tile opens the menu" branch already exists for when the menu
  is closed.

## Goals / Non-Goals

**Goals:**
- The starting ring is visible and deterministic from the first frame.
- Every seed offers one canister and one oxygen pickup in the ring.
- The tile menu opens only on explicit intent.

**Non-Goals:**
- No changes to the corridor guarantee, station position, resource amounts or
  HUD layout.
- No change to the tile menu options or closing behaviour.
- No changes to `src/port.js`.

## Decisions

- **Pre-scan in `init`.** Add `neighbours startCoord` to the initial `known`
  set. This reuses the exact ring definition of `Scan`, so the pre-scan and a
  later scan reveal the same shape, and costs no action slot or turn.
- **Ring override in tile generation, not in the model.** Define a pure
  `startingRing : Seed -> List (Coord, Tile)` that maps the eight ring cells to
  `Empty`, with one `Salvage Fuel` and one `Salvage Oxygen` at two distinct
  seed-chosen ring positions. Check the ring first in `tileAtWith`, before
  corridor resolution (and have `tileAt` go through the same path), so the
  model, pure tests and `tileAt` all see the same world. Ring cells are always
  non-blocking, so a corridor tile that falls in the ring (steps 1-2) stays
  passable, and `scheduledAt` never schedules before position 7, so no corridor
  salvage can land in the ring.
- **Seed-chosen positions.** Pick two distinct indices in a fixed ordering of
  the eight ring cells using two hash draws from the seed (adjusting the second
  if it collides with the first). This keeps placement deterministic per seed
  without biasing toward the corridor.
- **Menu opens only on explicit tap.** Remove the `menu = Just anchor` write in
  the commit branch of `tapTile`; committing only appends the moves. The
  existing branch that opens the menu when the queue-end tile is tapped while
  the menu is closed remains the single entry point. The old `tile-navigation`
  requirement is replaced by a REMOVED block plus two ADDED requirements: menu
  opening (`Tile action menu opens on explicit tap`) and menu presentation
  (`Tile action menu presentation`), because the old requirement combined both
  concerns and openspec rejects a MODIFIED block that renames a scenario.

## Risks / Trade-offs

- **Tests relying on the old ring contents.** The known-debris outline test
  uses seed 37 `(1,0)` as debris, and the detour fixture searches for debris
  that could land in the ring; both need a fixture tile outside the ring.
  `fogTests` "scan reveals the 8 neighbours" becomes true at init; adjust it to
  assert the pre-scan and keep a scan test on a moved ship.
- **Menu tests asserting auto-open.** Tests that expect `menu == Just target`
  after a commit change to expect `Nothing`; the reopen tests keep working
  because tapping the queue-end tile still opens the menu.
- **Touch flow.** After a commit, the queue-end tile is already hovered, so a
  further tap on it opens the menu; no extra hover step is needed.
- **Menu clamping is untested JS.** The flip/clamp for the "Menu is drawn on
  the canvas inside the world area" scenario lives in `src/port.js`
  (`menuLayout`) and the project has no JS test harness; accepted as
  pre-existing renderer behaviour, checked manually in the browser.
