# Design

## Context

See `proposal.md` - Why. Current state that shapes the approach:

- `src/port.js` owns pointer routing on the canvas. Its `click` handler checks `lastScreen` (null on the playing screen), then dialogue (`dialogueTap` port), then screen buttons, then HUD buttons (`pos.y >= lastHud.barY`), then `tileTap` for world tiles. The ship is drawn at `Math.floor(frame.shipX)` / `Math.floor(frame.shipY)`, a 16x16 (`tileSize`) mask relative to the logical canvas; `lastWorld.tileSize` and `lastFrame.shipX/Y` are available in the handler.
- `src/Main.elm` is a `Platform.worker`. `update` handles `ScreenAction` and `SeedReceived` directly, and forwards everything else to `updateGame`. `updateGame` gates input: `playing = model.screen == ScreenPlaying && model.dialogue == Nothing`, and `tutorialAllows msg model` rejects any message other than `Frame`/`Resize`/`HoverTile` except the current tutorial step's accepted input while a tutorial step is active on the playing screen. `tapTile` ignores taps while executing.
- `model.debug : Bool` is set by `Submit` when `model.queue == cheatQueue`, preserved by `startRun`, and rendered by `drawView` as `frame.debug = Just { seed, x, y }` whenever `model.debug` is true and the screen is `ScreenPlaying` or `ScreenResult`. `port.js` draws the top-left panel in both the dialogue branch and the normal HUD branch. Nothing about that readout needs to change.

## Goals / Non-Goals

**Goals:**

- Toggle `model.debug` from a gesture that is detected before the dialogue, tutorial and execution input gates, with no side effects on game state.
- Keep the recognition logic in Elm so the tap counting and toggling are unit-testable with pure `update` calls.
- Remove the now-unreachable `N`, `S`, `E`, `W` queue cheat and its tests.

**Non-Goals:**

- Moving or restyling the debug readout itself.
- Changing any other input routing, hit-testing, tutorial step logic or game rules.
- Keyboard, URL or DOM triggers.

## Decisions

### New `ShipTap Bool` message from `port.js`
Add a port `shipTap : (Bool -> msg) -> Sub msg` and wire it in `main` as `shipTap ShipTap`. In the canvas `click` handler, before any other routing, compute the logical pointer position, check it against the ship rect drawn on the last frame (`floor(frame.shipX) <= x < +tileSize`, same for `y`, only when the playing screen is active and not a screen layout is shown), and send `shipTap(true)` on a hit or `shipTap(false)` on a miss. The existing click routing then runs unchanged, so a ship tap still advances the dialogue, is ignored as a wrong tutorial input, clears hover, commits an armed scan or queues a return path exactly as before.

- Alternative: a dedicated `shipTap` message only on hits, and reset the count in `updateGame` on any other click. Rejected: `updateGame` does not see every click (dialogue taps are `DialogueTap` without a position, and HUD/screen clicks happen on other screens where they must not accidentally count); sending a `Bool` for every canvas click makes "strictly consecutive" a one-message rule in one place.
- Alternative: detect the gesture in `port.js` and only send a toggle when the count hits five. Rejected: puts the rule in untested JS and bypasses the model state; Elm tests could not cover it.

### Count lives in the model, handled before gating
Add `debugTaps : Int` to `Model` (init `0`, reset to `0` in `startRun`). In `update`, handle `ShipTap hit` before the `updateGame` fallback: when `model.screen == ScreenPlaying`, a hit increments the count and at five toggles `model.debug` (then resets the count to `0`); a miss resets the count to `0`; on any other screen the message is ignored (count unchanged). Because the branch returns from `update` without calling `updateGame`, the gesture bypasses the dialogue/tutorial/execution gates entirely and touches no game state beyond `debug` and `debugTaps`. `drawCmd` is sent for the resulting model as with other `update` branches so the panel appears or disappears immediately.

- Alternative: a `ToggleDebug` message sent by JS when five hits are seen. Rejected: the count then lives in JS; tests could not exercise the consecutive/reset rules through `update`.
- Alternative: allow `ShipTap` through `tutorialAllows` and handle it in `updateGame`. Rejected: `updateGame`'s `playing`/`tutorialAllows` checks and `tapTile`'s `executing` guard are exactly what we need to bypass, and punching holes in them weakens the tutorial input-gating requirement.

### Strict consecutive reset
Every canvas click sends `ShipTap` with a `Bool`; any miss resets the count. HUD and screen button clicks happen inside the `pos.y >= lastHud.barY` / `lastScreen` branches, so they must send `shipTap(false)` too (or simply send it unconditionally at the top of the handler for every click). Taps outside the canvas (outside the window) never reach the handler and leave the count unchanged; that is acceptable because the next ship tap still continues the sequence, and a stray off-canvas click is not a game click.

- Alternative: a time window (reset after a second of inactivity). Rejected by the user: strictly consecutive clicks is simpler and needs no clock in the model.

### Remove the queue cheat
Delete `cheatQueue`, `togglesDebug`, the special `Submit` branch in `updateGame` (leave `beginExecution model`), and the `debugTests` cases for the `N`, `S`, `E`, `W` queue. The `Submit` path becomes uniform again.

## Risks / Trade-offs

- [A player taps the ship five times by accident] → Unlikely in normal play (the ship tap with an empty queue only clears hover; with a non-empty queue it appends a return path, so rapid intentional ship taps are rare); the overlay is non-interactive and toggled off by five more taps.
- [Ship rect mismatch during a move tween] → `frame.shipX/Y` is the tweened screen position used to draw the ship, so the hit rect follows the drawn sprite on every frame; clicks during execution usually arrive between frames and hit the last drawn position, which is close enough within a 16 px tile.
- [Dialogue taps on the ship count] → That is intended: the gesture must work during the starting dialogue. The same clicks still advance the dialogue, matching normal canvas tap behaviour.
- [The `pure-elm-webgl-render` change deletes `port.js`] → This change lands first; that change has to carry the ship-rect hit test into its Elm pointer routing in `drawView`/`hitTest` and send the same `ShipTap` message, noted in its tasks/design when it is applied.
