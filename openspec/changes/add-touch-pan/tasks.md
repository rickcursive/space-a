# Tasks

## 1. Two-finger pan gesture in the canvas input layer

- [ ] 1.1 In `src/port.js`, track active `pointerType === "touch"` pointers (id → logical position) on `pointerdown`/`pointermove`/`pointerup`/`pointercancel`; when the second touch arrives send `pan` `{ phase: "start", x, y }` with the midpoint of the two logical positions, and verify by a manual browser check (`devenv shell --no-tui -- dev`) that a two-finger drag on the world moves the camera 1:1 with the midpoint
- [ ] 1.2 On `pointermove` of either touch while two are active, send `pan` `{ phase: "move", x, y }` with the updated midpoint; when fewer than two touches remain, send `pan` `{ phase: "end", x: 0, y: 0 }` once and keep the existing middle-button pan path unchanged; verify with `devenv test` that the existing pan tests still pass and by manual check that the view stays where the fingers left it
- [ ] 1.3 Respect the existing canvas pan guards in `src/port.js` (ignore touch pan while the full map overlay is open or on title/help screens) and verify that title/help and open-map two-finger drags leave the camera and view unchanged in the dev server
- [ ] 1.4 Confirm an open two-finger gesture keeps ship-follow suspended after release until the ship next moves (no new Elm code expected), verifying via `devenv test` on the existing camera tests and a manual check in the dev server

## 2. Suppress taps and previews for multi-touch gestures

- [ ] 2.1 In `src/port.js`, mark a gesture as consumed once two touches are active and make the `click` handler ignore events from that gesture; ensure lifting the remaining finger after a pan produces no tile tap, tile preview, HUD action, screen action or map open, verified by a manual check in the dev server
- [ ] 2.2 Keep single-finger touch taps unchanged (preview then commit, and the tutorial's first-tap rule once `fix-touch-tutorial-tap` is applied), verifying by manual check that a one-finger tap on a tile still previews and a second tap commits
- [ ] 2.3 Ensure the two-finger pan does not change zoom or the view when the finger distance changes (the midpoint stays the only pan input), verified by manual check in the dev server

## 3. Integration check

- [ ] 3.1 Run `devenv test` and `devenv shell --no-tui -- build`; all existing camera/pan, HUD and touch tests pass and the build succeeds
