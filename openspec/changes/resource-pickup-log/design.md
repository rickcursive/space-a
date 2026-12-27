# Design

## Context

See proposal.md - Why. `src/Main.elm` owns the state machine and builds the whole draw payload in `drawView`. Turn execution is frame-driven: `advanceExec` steps phases (`SalvagePhase resource target`, 300 ms), and a move that enters a salvage tile is resolved in `moveWithEvents` (`src/Main.elm:3195`) which already yields a `Salvaged resource amount` event. `src/port.js` draws everything on the canvas from the `DrawView` sent over the `draw` port: the tile layer first, then overlays, the ship and cues, the minimap (top-right of the world area, `frame.minimap`), the HUD bar, and finally map/screen overlays. A frame is requested again only while `frame.animating` is true (`animating = executing model || not (cameraSettled model) || model.dialogue /= Nothing || model.tutorial /= Nothing`), and `isIdleFrame` skips the draw when nothing visible changed.

The minimap (`minimapView`, `drawMinimap`) and the debug panel (`drawDebugPanel`, top-left, only when debug mode is on) are the closest precedents: small pure view-data records in `FrameView`, drawn by `port.js`, with no stored map/UI state in the save.

## Goals / Non-Goals

**Goals:**
- Keep the log purely in `Model` as transient data (not saved), fed at the one place a pickup is resolved.
- Do all timing in Elm on the frame clock, so the log is deterministic and testable through `stepFrame` like the rest of the animation.
- Keep the renderer dumb: Elm sends the ready-to-draw entries (resource, amount, progress) and `port.js` only draws them.

**Non-Goals:**
- No change to the existing tile pickup cue (ghost, floating amount, gauge flash) or the salvage phase duration.
- No new input, buttons, scrolling or log history beyond the cap; no change to the HUD bar, save format or `saveVersion`.
- No logging of non-pickup events (ticks, bumps, scans, pings), no running totals across the run.

## Decisions

- **Data**: add `type alias PickupLogEntry = { resource : Resource, amount : Int, age : Float }` and `log : List PickupLogEntry` on `Model` (newest first). `init` and `startRun` set it to `[]`; it is not part of `SavedRun` and `persistValue` ignores it.
- **Recording**: in `moveWithEvents`, next to `Salvaged Fuel fuelPickupAmount` and `Salvaged Oxygen oxygenPickupAmount`, prepend `{ resource = Fuel, amount = fuelPickupAmount, age = 0 }` (resp. `Oxygen`) to `model.log` and keep at most `logCap = 5` entries. Prepend-and-cap means the newest is always `List.head`, which `drawView` maps in order. Alternative: derive the log from `phasesFor` events during `advanceExec` — rejected because `resolve`/`submit` (clock-free) also performs pickups and tests call them directly; recording in `moveWithEvents` covers both the animated and the clock-free path with one line. Undo/preview (`previewStep`) never calls `moveWithEvents`, so the log takes no queued-but-unexecuted pickups.
- **Aging**: new `logDuration = 4000` and `logFade = 1000` (ms). In `stepFrame`, after `advanceExec`, run `advanceLog dt`: add `dt` to each entry's `age`, drop entries with `age >= logDuration`, and reset `prevFrame` as today. Because the frame delta is clamped to 50 ms, an entry is guaranteed to be sampled at least once in its fade second, so `port.js` needs no own clock.
- **Draw payload**: add `type alias LogView = { resource : String, amount : Int, alpha : Float }` and `log : List LogView` to `FrameView`. `drawView` maps `model.log` to `alpha = clamp 0 1 ((logDuration - age) / logFade)`, i.e. fully opaque during the hold, linearly fading over the last second; resource string reuses `resourceName` (`"fuel"` / `"oxygen"`). Alternative: pass `age` and `progress = age / logDuration` — rejected as the same pointwise transform as the cue progress, but `alpha` keeps the fade math in Elm where it is tested, and `port.js` uses `ctx.globalAlpha` like `drawSalvageCue` already does.
- **Animating / idle**: add `not (List.isEmpty model.log)` to `FrameView.animating`, and in `isIdleFrame`, when nothing else is animating, a non-empty `before.log`/`next.log` must compare entry ages so frames keep coming while an entry fades (`before.log /= next.log` keeps it non-idle; once all entries have expired both lists are empty and the frame is idle again, so the game stops requesting frames). This is the pitfall to avoid: without it, the log panel could freeze at partial alpha after the turn's execution ends.
- **Drawing in `port.js`**: `drawPickupLog(world, frame)` reads `frame.log`; when empty it draws nothing. Otherwise it draws a panel sized to the widest entry (`textWidth(text) + 2 * pad`, pad 3), positioned at `x = 2, y = debugPanelBottom` (0 when the debug panel is not shown — debug panel height is `2 * (CHAR_H + 2) + 6 = 24`), clamped inside the world area width/height so it never overlaps the minimap at narrow widths (minimap is `size + margin = 27 + 2` wide at the right edge; the panel is at most `textWidth("+8 FUEL") + 6 = 46 + 6 = 52` px wide, so only a logical width under ~90 px could collide; clamp its width to `world.width - minimapSize - 4` is unnecessary for the supported 240 px narrow buffer, so simply drawing at the left with at most 52 px keeps it clear of the minimap). One row per entry, `lineH = CHAR_H + 3 = 10`, newest at the top; each row drawn with `globalAlpha = entry.alpha` and the resource colour (`fuelColors.m`-based text colour `#7fc48f` for fuel, `#a6ecff` for oxygen, matching `drawSalvageCue`), text `"+" + amount + (fuel ? " FUEL" : " O2")`. Called after `drawMinimap` and before `drawScreen`/`drawMapOverlay` so it is dimmed along with the world by the full map and menu overlays. It is not in `lastHud`/`hudLayout`, so pointer routing (`tileAtLogical`, `lastHud.barY`, `lastScreen`, minimap/button hit-tests) is untouched and clicks over the log fall through to the world tile underneath.
- **Tutorial cockpit dim**: `drawCockpitCue`/`dimExcept` run after the HUD; the log is drawn before them, so during a tutorial cue dim it is dimmed like the world, consistent with the minimap. Alternative: draw it after dimming — rejected, the minimap is dimmed too.

## Risks / Trade-offs

- [Log freezes mid-fade because no more frames are requested] → `animating` and `isIdleFrame` include the log entries; test that frames stay non-idle while an entry is visible and become idle once it expires.
- [A queued-but-never-submitted path logging a pickup] → only `moveWithEvents` records; `previewStep` is untouched. Test that picking up after `resolve`/execution adds exactly one entry per pickup.
- [Several pickups in one turn appearing at once and pushing out older ones] → cap 5 with newest first; test both pickups remain and a sixth drops the oldest.
- [Overlap with the debug panel or minimap in small windows] → log is offset below the debug panel and, at 52 px max width in the 240 px narrow logical buffer, stays clear of the right-edge minimap; no clipping needed.
- [Old saves / restored runs] → log is absent from `SavedRun`, so old saves decode unchanged and restored runs start with an empty log.
