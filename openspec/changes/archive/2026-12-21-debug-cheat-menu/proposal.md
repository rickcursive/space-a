# Proposal

## Why

While playing, a run is hard to reproduce or diagnose: the world is generated from a random seed and the ship's position is only visible as pixels on the map, with no way to read either value. A hidden debug readout gives the seed and ship coordinates on demand, without cluttering the normal game UI or adding controls to the cockpit.

## What Changes

- Add a hidden **debug overlay** that shows the world seed and the ship's current coordinates (`X`, `Y`) on the canvas in the pixel-art style.
- The overlay is toggled by a **cheat code**: queue the four actions `N`, `S`, `E`, `W` (a pointless loop that returns the ship to its starting tile) and press `Submit`. The turn still plays out normally (fuel and oxygen drop, the turn counter advances) and the overlay toggles on or off.
- The debug state survives starting a new run (`Play again` / `Start`) once toggled.
- The overlay is non-interactive: it never intercepts pointer input, tile taps, hover, the HUD, or menu screens.
- The overlay is shown while a run is in progress and on the result screen, and is not drawn on the title or how-to-play screens (no run exists there).

## Capabilities

### New Capabilities
- `debug-overlay`: the hidden cheat-code toggle, its run-persistent debug state, and the on-canvas readout of the world seed and ship coordinates.

### Modified Capabilities
<!-- none: canvas-hud already requires all UI to be drawn on the canvas and its pointer routing is unchanged by a non-interactive overlay -->

## Impact

- `src/Main.elm`: `Model` gains a `debug : Bool` flag; `Submit` in `updateGame` detects the cheat queue; `startRun` preserves the flag; `FrameView` gains a debug payload (`seed`, `x`, `y`).
- `src/port.js`: draws the debug panel in the world area using the existing bitmap font and panel colors; no new hit-testing.
- `tests/GameTest.elm`: tests for the cheat trigger, toggle, persistence across runs, and the draw payload.
- No changes to world generation, turn rules, input ports, or existing specs.
