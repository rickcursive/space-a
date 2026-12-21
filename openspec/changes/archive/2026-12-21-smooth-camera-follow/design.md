# Design

## Context

See proposal.md - Why. Current camera state and flow in `src/Main.elm`:

- `camera : Coord` is the tile at the world-area centre; `viewportToWorld`,
  `worldToViewport`, `tileViewAt`, overlays, menu anchor and hover all map
  through `cameraFloat` (currently `pan.from -> pan.to` eased over 120 ms, or
  the integer `camera` when idle). `port.js` draws tiles with
  `camFracX/camFracY = cam - round cam` and draws the ship at fractional
  screen coordinates, so it needs no change.
- `deadZoneMargin` = `(min 2 (cols // 2 - 1), min 2 (rows // 2 - 1))`;
  `recenter` runs only from `startNextPhase` after a move applies, comparing
  the integer `ship` with the anchor (or `pan.to` if a pan is running — a jump
  bug when pans overlap).
- `stepFrame` clamps `dt` to 50 ms and advances the pan, dialogue and exec;
  `isIdleFrame` and `drawView.animating` treat `pan /= Nothing` as animating.
- Tests (`tests/GameTest.elm:1579-1651`) assert `pan.to`, `pan == Nothing`
  after, and `camFracY` in (0,1) mid-pan; `runExecution` / `runUntilExecEnd`
  loop while `exec /= Nothing || pan /= Nothing`.

## Goals / Non-Goals

**Goals:**
- Smooth, non-snappy camera: continuous critically damped spring toward the
  anchor, starting from rest and settling without overshoot.
- Wider hysteresis (4-tile dead zone) with the anchor checked every frame
  against the tweened ship position.
- Stable at any frame time; deterministic in tests with synthetic timestamps.

**Non-Goals:**
- Changing `port.js`, tile sizes, HUD layout, ship tween or phase durations.
- Look-ahead, user-controlled camera, or zoom.

## Decisions

### Replace the pan tween with a critically damped spring
Drop `pan : Maybe Pan` and `panDuration`; add to `Model`:

```
camPos : { x : Float, y : Float }   -- rendered camera tile position
camVel : { x : Float, y : Float }   -- spring velocity (tiles/s)
```

`camera : Coord` stays as the integer anchor (the dead-zone target). Each
frame, `stepFrame` integrates the spring toward `toFloat camera.x/y` using the
closed-form critically damped step with `ω = 14 rad/s`. Frame time `dt` is in
milliseconds, so it is converted with `dtSec = dt / 1000` before use:

```
dt  = dt_ms / 1000
x   = camPos - target
e   = e ^ (-ω·dt)
camPos' = target + (x + (camVel + ω·x)·dt) · e
camVel' = (camVel - (camVel + ω·x)·dt·ω) · e
```

and snaps to the target (position = target, velocity = 0) when
`|camPos - target| < 0.001` tiles, so the camera actually settles. Closed form
is stable at any `dt` (already clamped to 50 ms) and needs no sub-stepping.
Alternative: per-frame exponential lerp (`cam += (target - cam) * k`) —
simpler but frame-rate dependent and starts with a velocity discontinuity;
rejected. Alternative: keep the tween and tune duration/easing — rejected as
it still cannot ease out of continuous re-targeting.

### Anchor updated every frame from the tweened ship position
Move `recenter` out of `startNextPhase` (remove the `isMove` call) and into
`stepFrame`, after `advanceExec` so it sees the current tweened position. The
check compares the fractional ship position from `shipTrackFloat` (the move
tween position, or the integer ship otherwise — the bump nudge is excluded so
it cannot trigger a spurious re-centre at the margin edge) against the
anchor using the same `> mx` / `> my` margin, and sets
`camera = model.ship` (the integer tile) when it crosses. Since the ship's
position is monotonic between tiles, this fires as soon as the animated
position passes the margin, i.e. before the move lands. The ship position is
only tweened during a move phase; otherwise it is the integer `ship`.

### Dead zone margin 4
`deadZoneMargin` becomes `min 4 (cols // 2 - 1)` (and rows), clamped at 0. On
typical grids (25x20+ tiles) this gives 4; tiny grids still clamp as before.

### Rendering and hit-testing
`cameraFloat` returns `(camPos.x, camPos.y)` directly; the integer `camera`
remains for hit-testing/`viewportToWorld` round-trips (unchanged, it rounds
`cameraFloat`). `camFracX/camFracY` are computed from `camPos` as before.

### Frame keep-alive
Define `cameraSettled : Model -> Bool` = `camPos == target && camVel == 0`
(after the epsilon snap). Replace `pan /= Nothing` in `isIdleFrame` (both
`next` and `before`) and in `drawView.animating` with `not (cameraSettled …)`.
Tests' `runExecution`/`runUntilExecEnd` use the same predicate instead of
`pan /= Nothing`.

## Risks / Trade-offs

- [Spring keeps the draw loop alive] → epsilon snap zeroes position error and
  velocity, so `cameraSettled` becomes true and frames stop; test that the
  camera reaches exactly the anchor and `animating` is false afterwards.
- [Tests assert `pan` internals] → rewrite the camera tests against `camPos`,
  `camVel`, `camera` and `drawView.camFrac*`; keep the behavioural guarantees
  (no snap, settles centred, small moves still, narrow clamp).
- [Per-frame anchor check fires earlier than before] → intended: the anchor
  moves to the ship's integer tile as the tween crosses the margin; the final
  camera position after a turn is still the ship's tile (centred).
- [Large `dt` after tab switch] → `dt` is clamped to 50 ms already; closed-form
  integration stays stable.
