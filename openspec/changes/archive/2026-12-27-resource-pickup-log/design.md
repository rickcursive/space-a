# Design

## Context

See proposal.md - Why. `src/Main.elm` owns the state machine and builds the whole draw payload in `drawView`. Turn execution is frame-driven: `advanceExec` steps phases (`SalvagePhase resource target`, 300 ms), and a move that enters a salvage tile is resolved in `moveWithEvents` (`src/Main.elm:3195`) which already yields a `Salvaged resource amount` event. `src/port.js` draws everything on the canvas from the `DrawView` sent over the `draw` port: the tile layer first, then overlays, the ship and cues, the minimap (top-right of the world area, `frame.minimap`), the HUD bar, and finally map/screen overlays. A frame is requested again only while `frame.animating` is true (`animating = executing model || not (cameraSettled model) || model.dialogue /= Nothing || model.tutorial /= Nothing`), and `isIdleFrame` skips the draw when nothing visible changed.

The minimap (`minimapView`, `drawMinimap`) and the debug panel (`drawDebugPanel`, top-left, only when debug mode is on) are the closest precedents: small pure view-data records in `FrameView`, drawn by `port.js`, with no stored map/UI state in the save.

## Goals / Non-Goals

**Goals:**
- Keep the log purely in `Model` as transient data (not saved), fed at the one place a pickup is resolved.
- Do all timing in Elm on the frame clock, so the flight and the fade are deterministic and testable through `stepFrame` like the rest of the animation.
- Keep the renderer dumb: Elm sends the ready-to-draw flight positions, entries and alphas, and `port.js` only draws them.

**Non-Goals:**
- No change to the existing tile pickup cue (ghost, floating amount, gauge flash) or the salvage phase duration.
- No new input, buttons, scrolling or log history beyond the cap; no change to the HUD bar, save format or `saveVersion`; no new asset sprites (the flight reuses the fuel/oxygen tile masks).

## Decisions

- **Data**: add `type alias PickupLogEntry = { resource : Resource, amount : Int, age : Float, target : Coord }` and `log : List PickupLogEntry` on `Model` (newest first). `init` and `startRun` set it to `[]`; it is not part of `SavedRun` and `persistValue` ignores it.
- **Recording**: in `moveWithEvents`, on the `Salvage Fuel` and `Salvage Oxygen` branches, prepend `logPickup Fuel fuelPickupAmount target model.log` (resp. `Oxygen`) — `{ resource, amount, age = 0, target }` — and keep at most `logCap = 5` entries. `target` is the picked tile, the flight's start point. Alternative: derive the log from `phasesFor` events during `advanceExec` — rejected because `resolve`/`submit` (clock-free) also perform pickups and tests call them directly; recording in `moveWithEvents` covers both paths with one line. Undo/preview (`previewStep`) never calls `moveWithEvents`, so the log takes no queued-but-unexecuted pickups.
- **Flight and aging**: `logFlyDuration = 300`, `logDuration = 4000`, `logFade = 1000` (ms). In `stepFrame`, after `advanceExec`, `advanceLog dt` adds `dt` to each entry's `age` and drops entries with `age >= logFlyDuration + logDuration`. An entry with `age < logFlyDuration` is in flight; otherwise it is settled in the log. Because the frame delta is clamped to 50 ms, every entry is sampled many times during the flight and at least once in its fade second, so `port.js` needs no own clock.
- **Draw payload**: `FrameView` gains `log : List LogView` and `logFlights : List LogFlight`.
  - `LogView = { resource : String, amount : Int, alpha : Float }` for entries with `age >= logFlyDuration`, `alpha = clamp 0 1 ((logDuration - (age - logFlyDuration)) / logFade)` — fully opaque for 3 s of the 4 s stay, linear fade over the last second; resource string reuses `resourceName`.
  - `LogFlight = { resource : String, amount : Int, progress : Float, x : Float, y : Float }` for entries with `age < logFlyDuration`, `progress = age / logFlyDuration`, `(x, y)` the picked tile's centre in logical px computed straight from the camera and grid (not the rounded `worldToViewport`), so the flight stays aligned with the fractional camera.
  - Alternative: pass `age` and let `port.js` derive alpha — rejected, the fade math stays in Elm where it is tested and `port.js` uses `ctx.globalAlpha` like `drawSalvageCue` already does.
- **Animating / idle**: add `not (List.isEmpty model.log)` to `FrameView.animating`, and in `isIdleFrame`, when nothing else is animating, `before.log /= next.log` keeps the frame non-idle so frames keep coming while an entry flies and fades; once all entries are dropped both lists are empty and the frame is idle again. Without this the log or a flight could freeze after the turn's execution ends.
- **Drawing in `port.js`**:
  - `logLayout(world, frame)` gives the panel rect: fixed width `textWidth("+8 FUEL") + 2 * pad` (`pad = 3`, `lineH = CHAR_H + 3 = 10`), bottom-left at `x = 2`, `y = world.height - frame.hudHeight - boxH - 2` (world area above the HUD bar), growing upward as entries are added.
  - `drawLogFlights` draws each flying entry as its resource sprite mask (fuel canister / oxygen bubble cluster, `fuelMask` / `oxygenMask`) centred on a quadratic Bézier from the pick tile to the log border point `(l.x + l.w, world.height - frame.hudHeight - 4)` with an upward control point (`cy = min(f.y, targetY) - 18`), fading out over the last 15 % of the flight.
  - `drawPickupLog` draws the bordered panel and the settled `frame.log` entries newest first, `globalAlpha = entry.alpha`, text `"+" + amount + (fuel ? " FUEL" : " O2")` in `#7fc48f` / `#a6ecff` (matching `drawSalvageCue`).
  - Both are called after the ship and cues and before the minimap, `drawScreen` and `drawMapOverlay`, so they are dimmed with the world by the map/menu overlays. Neither is in `lastHud`/`hudLayout`, so pointer routing (`tileAtLogical`, `lastHud.barY`, `lastScreen`, minimap/button hit-tests) is untouched and clicks over the log fall through to the world tile underneath.
- **Tutorial cockpit dim**: `drawCockpitCue`/`dimExcept` run after the HUD; the log and flights are drawn before them, so during a tutorial cue dim they are dimmed like the world, consistent with the minimap.

## Risks / Trade-offs

- [Log or flight freezes because no more frames are requested] → `animating` and `isIdleFrame` include the log entries; test that frames stay non-idle while an entry flies and fades and become idle once it expires.
- [A queued-but-never-submitted path logging a pickup] → only `moveWithEvents` records; `previewStep` is untouched. Test that picking up after `resolve`/execution adds exactly one entry per pickup.
- [Several pickups in one turn appearing at once and pushing out older ones] → cap 5 with newest first; test both pickups remain and a sixth drops the oldest.
- [Overlap with the minimap or HUD bar in small windows] → the panel is bottom-left anchored 2 px above the HUD bar and at 52 px max width in the 240 px narrow logical buffer stays clear of the top-right minimap; no clipping needed. The top-left debug panel no longer collides with it either.
- [Old saves / restored runs] → log is absent from `SavedRun`, so old saves decode unchanged and restored runs start with an empty log.
