# Design

## Context

See `proposal.md` - Why. The project is a fresh devenv (Nix) repository with OpenSpec initialized and
no application code yet. The toolchain is Elm; the PoC runs in a browser and must render crisp
pixel art on a Canvas 2D surface driven by Elm state.

## Goals / Non-Goals

**Goals:**
- Keep all game rules in pure, testable Elm; keep the JS side to a thin Canvas 2D renderer.
- Deterministic world content from `(seed, x, y)` with no stored map data.
- A turn resolves atomically: run the queued actions in order, then apply world tick hooks.
- Small, replaceable rendering layer so the art pipeline can evolve without touching game logic.

**Non-Goals:**
- Multiplayer, persistence, or saving runs beyond the seed.
- Sprite animation, particles, sound, or an asset pipeline for this PoC.
- Chunked or incremental world storage; tile content is computed on demand.
- Multiple ship types, stations, or interacting world objects beyond the PoC tile kinds.

## Decisions

- **Elm 0.19 with elm-css (`rtfeldman/elm-css`)** for HUD, queue, and status display. No
  `elm-css` CLI: styles are produced in Elm and emitted as a `<style>` node, so no extra tool is
  needed and styles stay type-checked. Alternative: plain CSS files (simpler, untyped) or the
  elm-css CLI (not packaged in nixpkgs elmPackages; unnecessary here).
- **Canvas 2D through one outgoing port.** `Model` is sent to JS as a draw view; the renderer
  draws the visible viewport, fog, ship, and station with `imageSmoothingEnabled = false`. The
  port carries a compact view description (`Viewport` record), not the whole model. Alternative:
  DOM tile grid (re-layout cost on camera moves, awkward effects) or `elm-canvas` (less mature).
- **World content = pure hash function.** `tileAt : Seed -> Int -> Int -> Tile` hashes the seed and
  coordinates into a tile kind and, for salvage, the resource it carries. No world state is stored
  besides the seed. Alternative: generated chunks cached in the model (premature).
- **State model.** `Model` holds `seed`, `ship { x, y }`, `fuel`, `oxygen`, `queue : List Action`,
  `known : Set (Int, Int)` (visited tiles, including scanned ones), `collected`, `turn`, `status`
  (`Playing | Won | Lost`). `Coord` is a record `{ x : Int, y : Int }`. The viewport follows the
  ship.
- **Turn resolution.** `submit : Model -> Model` folds the queued actions over the model (moving,
  blocking on debris, revealing visited tiles, applying scans), then calls `tick` once (fuel -1,
  oxygen -1 with a floor of 0), then evaluates win/lose. Order matters: the station check comes
  first, so docking wins even if the tick empties fuel or oxygen; otherwise depletion loses.
- **Scan visibility.** Scan adds the eight neighbours to the visited set, so scanned tiles stay
  visible permanently, exactly like visited ones.
- **Action limit N** is a constant in the model for the PoC; chosen so a full queue is
  meaningful for the grid viewport.
- **Tooling via devenv.** Add `languages.elm.enable = true`, `elm-test-rs`, and the build runner
  (e.g. `elm-live`/`vite` or a simple static server) to `devenv.nix`. Update `docs/setup.md`
  and `AGENTS.md` if commands or requirements change.
- **Tests** target pure logic with `elm-test` / `elm-test-rs`: world generation, fog transitions,
  queue editing and resolution, tick hooks, win/lose.

## Risks / Trade-offs

- [Elm ports add a JS boundary] -> Keep the port payload a plain JSON view record and test the
  pure game logic in Elm tests; the renderer can be replaced without touching rules.
- [Canvas redraw cost on large viewports] -> Only redraw on model changes (turn resolved), not
  every animation frame; viewport size is fixed and small.
- [Determinism of a custom hash] -> Use a fixed integer mixing function and cover same-seed
  equality in tests; avoid floating point.
- [Tile spikes/sprite sheets delayed] -> Ship an initial palette/vector-ish renderer for the PoC
  and add the sprite sheet behind the same renderer interface later.
- [Win check timing] -> Pin the order (resolve actions -> tick -> check status) in a test so a
  future refactor cannot make docking win after fuel hits zero.
