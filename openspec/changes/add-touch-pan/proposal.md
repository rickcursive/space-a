# Proposal

## Why

The camera can only be panned with a middle-mouse drag, which touch devices do
not have. A two-finger drag is the natural touch equivalent and reuses the
panning already implemented in the game logic (`PanStart` / `PanMove` /
`PanEnd`, 1:1 camera movement, follow suspension), so touch players get the
same camera control as mouse players.

## What Changes

- Dragging with two fingers over the canvas SHALL pan the camera 1:1 with the
  fingers' midpoint in logical pixels, under the same rules as the middle-mouse
  drag: works whenever the world is drawn (playing, station, result, dialogue
  and execution), is disabled on the title and help screens, clears the hovered
  target, and suspends ship-follow until the ship next moves.
- Two-finger input SHALL be pan only: it SHALL NOT tap tiles, HUD controls,
  menu options or screen buttons, SHALL NOT open the tile menu or the map, and
  SHALL NOT commit a path or dialogue advance. A single-finger tap keeps its
  existing tile preview / two-tap commit behaviour.
- A gesture that becomes a two-finger pan SHALL NOT also produce a tap when
  either finger lifts: the pan ends when fewer than two touches remain and no
  tap is emitted for that gesture.
- Pinch-zoom and wheel zoom remain out of scope; the distance between the two
  fingers SHALL NOT zoom the view.
- `canvas-hud` spec: the "Middle-mouse drag pans the camera" requirement is
  updated so two-finger touch drag is in scope instead of "touch panning is out
  of scope", and a new requirement covers two-finger touch pan input.

## Capabilities

### New Capabilities

(none)

### Modified Capabilities

- `canvas-hud`: "Middle-mouse drag pans the camera" — touch panning is now in
  scope via a two-finger drag with the same 1:1 rules (only wheel and zoom
  stay out of scope); new requirement "Two-finger touch drag pans the camera
  and is pan only" covering the gesture recognition, the screens where it
  works, and the suppression of taps, HUD actions and screen buttons.

## Impact

- `src/port.js`: track active touch pointer ids and their positions; start,
  move and end the existing `pan` port with the two-finger midpoint in logical
  pixels; suppress tap/hover/click handling for a touch gesture that became a
  pan and for the pointer events of a multi-touch gesture.
- `src/Main.elm`: no logic change expected — `panStart` / `panMove` / `panEnd`
  and `panAllowed` are pointer-type agnostic; only the tutorial-tap change
  (`fix-touch-tutorial-tap`) touches the same touch routing in `src/port.js`.
- `tests/GameTest.elm`: panning logic tests already exist against
  `PanStart`/`PanMove`/`PanEnd`; add coverage for touch-pan message sequences
  only if the touch routing grows Elm-side state.
- No save format, layout, HUD, mining or tutorial changes.
