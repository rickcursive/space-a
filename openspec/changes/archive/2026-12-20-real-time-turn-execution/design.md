# Design

## Context

See proposal.md - Why. Constraints from the current code (`src/Main.elm`,
`src/port.js`, `tests/GameTest.elm`):

- `submit` folds the whole queue through `step` synchronously, then `tick`,
  `evaluate`, and clears the queue in one `update` call; one `draw` per submit.
- There is no clock: `main` is a `Platform.worker` with only input ports.
- The view is pinned to `model.ship`: `viewportToWorld`, `worldToViewport`,
  `tileViewAt`, `gridSize`-based overlays, `menu` anchor in `drawView`, and the
  ship position in `port.js` all assume the ship is at the world-area centre.
- `move` returns a model only; a blocked move silently adds debris to `known`,
  and salvage/scan/tick emit no events.
- Rule functions (`step`, `resolve`, `tick`, `evaluate`, `submit`) are pure and
  heavily tested (`tests/GameTest.elm`); existing tests must keep passing.
- Elm 0.19.2, only `elm/core` and `elm/json` as direct deps.

## Goals / Non-Goals

**Goals:**
- Real-time turn execution driven by a browser frame clock, with the same
  final state as the synchronous rules.
- Per-action feedback cues: move tween, bump, scan ring, salvage float/gauge
  flash, tick gauge flash; HUD queue draining with current-action highlight.
- Camera tile anchor with dead-zone margin and smooth pan re-centring; all
  coordinate mapping, rendering and hit-testing follow the camera.
- Pure, testable executor logic; synthetic timestamps in tests, no browser.

**Non-Goals:**
- Changing game rules, action costs, world generation, fog rules or the
  resource/tick model.
- New Elm dependencies, new pages, sound, particles beyond the cues listed.
- Replacing the pixel-art canvas or the bitmap font.
- Mid-turn player input or cancel/skip controls.

## Decisions

### Frame clock as a port, not `Time.every`
Add `port frame : (Float -> msg) -> Sub msg` (ms timestamp from
`requestAnimationFrame` in `port.js`). Keeps `elm.json` unchanged and gives
real frame times; `Time.every` would add `elm/time` as a direct dep and a
timer channel. The executor takes timestamps as plain numbers, so tests call
`update (Frame t)` directly.

### Executor state machine in the model
Add an `Execution` value to `Model` (or `exec : Maybe Exec`):

```
type alias Exec =
    { plan : List Action        -- remaining actions
    , action : Maybe Action     -- currently running
    , phase : Phase             -- what is animating now
    , elapsed : Float           -- ms in current phase
    , events : List Event       -- cues to render
    , tickPending : Bool
    }
```

Phases: `MovePhase from to`, `BumpPhase target`, `ScanPhase`, `TickPhase`,
`Done`. On `Submit`, instead of `submit` resolving immediately, build `Exec`
from `model.queue` and the current model; input locks (`interactive` off,
queue controls disabled) while `exec /= Nothing`. On `Frame t`, advance
`elapsed`; when a phase's duration elapses, apply the corresponding `step`
result to the model, pop the next action, or run `tick` and finish.

The pure rules stay the source of truth: the executor calls `step` (or a small
`stepWithEvents : Action -> Model -> (Model, List Event)`) per action, and
`tick`/`evaluate` at the end. A test folds `step` over the queue + `tick` and
compares with the executor's final model.

Durations: move 150 ms, bump 200 ms, scan 250 ms, tick 200 ms, salvage reuses
the move tween plus a 200 ms float. Camera pan 120 ms.

### Feedback events as data
`stepWithEvents` returns `(Model, List Event)` where
`Event = Moved from to | Bumped Coord | Scanned | Salvaged Resource Int |
Ticked`. `step` becomes a thin wrapper discarding events, so existing tests
and `resolve` are unchanged. The draw payload carries the current phase's
event/elapsed so `port.js` can render tweens and cues without game logic.

### Camera as a tile anchor with dead zone
Add `camera : Coord` to `Model` (the tile at the world-area centre, starts at
`startCoord`). `viewportToWorld`/`worldToViewport`/`tileViewAt`/overlays/menu
use `model.camera` instead of `model.ship`; the ship's screen position is
`ship - camera + half`. Dead-zone margin `m = 2` clamped to
`min 2 (cols // 2 - 1)` (and rows), checked at tile boundaries after each move
applies (not mid-tween). When `|ship.x - camera.x| > mx` or
`|ship.y - camera.y| > my`, set a `pan` (from current camera to new camera =
ship position) animated over 120 ms; the camera is stored as integer tile plus
a fractional offset `panFrom/panT` in the view model for rendering and
hit-testing during the pan. Input is locked during execution, so hit-testing
only matters after the pan ends (or uses the rounded current camera).

### Ship rendering position
The ship's draw position is fractional: tile coordinate + tween fraction.
During a move tween the ship renders between `from` and `to`; during a bump it
renders a 1/4-tile offset toward the target that returns to 0. `port.js`
draws the ship from explicit `shipPx` (logical px) in the payload rather than
recomputing centre.

### HUD queue progress
`HudView` gains `queue` remaining labels and `activeSlot : Maybe Int`; while
executing, `queue` is the remaining actions (or original minus completed) and
`activeSlot` highlights the running one. Existing HUD fields keep their shape.

### Cues rendered in `port.js`
- bump: debris tile flashes (alpha pulse) for the bump phase; ship nudge.
- scan: ring drawn over the 8 neighbours with radius growing with `elapsed`.
- salvage: `+2` text floating up at the tile; gauge flash (`flash` flag in
  HUD view with remaining ms).
- tick: both gauges flash.
All driven by `exec` phase + elapsed in the draw payload; no timers in JS
except `requestAnimationFrame` sending `frame`.

## Risks / Trade-offs

- [Existing tests call `submit` and expect instant resolution] → keep
  `submit` as the synchronous rule function; add a separate `startTurn` /
  `beginExecution` used by `update Submit`, and test the executor separately.
  `resolve`/`submit` remain the reference for final-state equivalence.
- [Hit-testing during camera pan] → input is locked while executing, and the
  pan completes within the same execution window; hit-testing uses the
  current (possibly fractional) camera rounded, so taps during the short pan
  are still correct.
- [Small viewports: dead zone larger than half the grid] → clamp the margin
  to at most half the visible columns/rows minus one, so the ship can always
  be centred; on tiny grids the margin may be 0 (equivalent to current
  behaviour).
- [Frame timing in tests / browsers] → executor consumes elapsed ms from
  timestamps; tests pass synthetic frames. Large frame gaps are clamped per
  frame to avoid skipping phases on tab switch.
- [Duplicate draw cost] → `draw` fires on each frame only while executing or
  panning; idle frames do not trigger draws.
