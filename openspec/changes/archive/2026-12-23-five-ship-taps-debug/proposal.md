# Proposal

## Why

The debug overlay's only toggle is the `N`, `S`, `E`, `W` cheat turn, which is unreachable while the starting dialogue, the tutorial or a turn execution is active: dialogue taps are rerouted away from tile taps, the tutorial only accepts its highlighted step input, and taps during execution are ignored. That is exactly when the seed and ship coordinates are most useful for diagnosing tutorial and dialogue problems.

## What Changes

- Replace the `N`, `S`, `E`, `W` cheat code with a pointer gesture: five consecutive clicks on the ship's tile toggle the debug overlay on or off.
- The gesture works on the playing screen in every input state: during the starting dialogue, during the tutorial at any step (including cues), while a turn is executing, and during normal play. It does not change game state (queue, hover, armed ability, ship, resources, turn, tutorial step, dialogue) beyond toggling the overlay.
- "Consecutive" is strict: any click that is not on the ship's tile (another tile, a HUD button, a dialogue tap elsewhere) resets the count to zero. A new run also resets it.
- Remove the old `N`, `S`, `E`, `W` queue cheat, its detection on `Submit` and its spec requirement.
- The readout itself is unchanged: the same top-left panel with the seed and ship coordinates, shown while a run exists (playing screen, including dialogue and tutorial, and the result screen), toggled off by the gesture, preserved across runs, and hidden on a fresh load and on title/help.

## Capabilities

### New Capabilities

(none)

### Modified Capabilities

- `debug-overlay`: the cheat-code toggle requirement is replaced by the five-consecutive-ship-taps toggle; the purpose text, persistence wording and other requirements are adjusted to refer to the gesture instead of the cheat queue, and the gesture is explicitly allowed during dialogue, tutorial and turn execution.

## Impact

- `src/Main.elm`: add a ship-tap message and tap count to the model, handle it before input gating in `update`; remove `cheatQueue`, `togglesDebug` and the special `Submit` branch; `startRun` resets the count; `drawView` debug payload unchanged.
- `src/port.js`: click handler detects whether the logical click position falls inside the ship's 16x16 screen rect (from the last frame's ship position) and sends the ship-tap port message before the existing dialogue/screen/HUD/tile routing; the routing itself is unchanged. New port `shipTap : (Bool -> msg) -> Sub msg` (or equivalent) wired in `Main.main`.
- `tests/GameTest.elm`: replace the cheat tests in `debugTests` with gesture tests (five taps toggle on, five more toggle off, non-ship click resets, works during dialogue/tutorial/execution, ignored outside the playing screen, payload unchanged).
- `openspec/specs/debug-overlay/spec.md`: synced on archive.
- The in-flight `pure-elm-webgl-render` change deletes `port.js` and moves pointer hit-testing to Elm; this change lands first and the renderer change must carry the ship-rect tap check over in its pointer routing.
