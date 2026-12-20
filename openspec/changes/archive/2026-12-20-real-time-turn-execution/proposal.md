# Proposal

## Why

Submitting a turn resolves the whole action queue in a single frame: the ship
teleports to its destination, fog pops in, and a blocked move looks like
nothing happened. The player gets no real-time feedback while the queue
executes, and the view is rigidly pinned to the ship so every tile step
shifts the whole world. Smooth, step-by-step resolution with visible cues for
moves, bumps, scans, salvage and the world tick makes the turn legible and the
game feel alive.

## What Changes

- Turns resolve in real time after Submit: the queued actions execute one
  after another on a clock, each with its own visual phase, followed by the
  world tick. The resulting game state is identical to today's instant
  resolution.
- Visual feedback during execution:
  - move: smooth tween from one tile to the next (~150 ms),
  - bump into debris: the ship nudges toward the debris and springs back while
    the debris tile is revealed and flashes,
  - scan: an expanding ring over the 8 neighbours,
  - salvage: a floating "+2" and a flash on the affected HUD gauge,
  - tick: both gauges flash as fuel and oxygen drop.
- HUD queue drains slot by slot as actions execute; the currently executing
  action is highlighted; controls stay disabled until the turn finishes.
- Camera anchor replaces the hard-centred ship: a dead-zone margin (about 2
  tiles, clamped to half the visible grid) lets the ship drift from the centre
  during a turn; when it crosses the margin the camera smoothly pans to
  re-centre the ship. No snapping.
- Viewport/world coordinate mapping, tile rendering, overlays, menu anchor and
  pointer hit-testing are derived from the camera tile instead of the ship.
- A frame-clock port (`requestAnimationFrame` in `port.js`) drives execution
  and animations; no new Elm dependencies.

## Capabilities

### New Capabilities
- (none)

### Modified Capabilities
- `turn-queue`: Submit no longer resolves instantly; queued actions execute
  sequentially over time with a per-action visual phase and the tick at the
  end, while input stays disabled until resolution completes.
- `canvas-hud`: the view is anchored to a camera tile with a dead-zone margin
  and smooth re-centring pan instead of the ship always centred; the canvas
  renders the execution animations and feedback cues; a frame clock drives
  them.
- `poc-scenario`: blocked moves, salvage pickups and docking show their
  feedback during resolution; resolution still stops at the station and
  produces the same final state.
- `tile-navigation`: viewport/world mapping, reachable outline, preview paths
  and menu anchoring follow the camera tile; navigation input is ignored while
  a turn is executing.

## Impact

- `src/Main.elm`: new execution state (executor phases, animation timers,
  camera anchor), `Submit` starts execution instead of resolving, new `frame`
  port, `update` handles frame ticks, draw payload extended with camera, ship
  position, queue progress and feedback cues.
- `src/port.js`: sends animation frames through the new port; draws tiles,
  overlays, ship and cues from camera-relative coordinates; renders tweened
  ship position and feedback overlays.
- `tests/GameTest.elm`: existing rule tests keep passing against the
  synchronous rule functions; new tests for executor phase order, final state
  equivalence, bump/scan/salvage events, camera dead zone and pan, and
  input blocking during execution.
