# Tasks

## 1. Debug state and cheat trigger

- [x] 1.1 In `src/Main.elm`, add `debug : Bool` to `Model`, set it to `False` in `init`, and copy `debug = model.debug` in `startRun`; verify with tests that `init 42` has `debug == False` and that `startRun seed { base | debug = True }` keeps `debug == True`.
- [x] 1.2 Add a `cheatQueue = [ North, South, East, West ]` constant and a `togglesDebug : List Action -> Bool` helper (or equivalent comparison) in `src/Main.elm`; verify with tests that the exact sequence matches and shorter/longer/reordered queues (e.g. `[ North, South ]`, `[ South, North, East, West ]`, `[ North, South, East, West, Scan ]`) do not.
- [x] 1.3 In `updateGame`'s `Submit` branch, toggle `model.debug` when the queue matches the cheat code and still call `beginExecution`; verify with tests that `Submit` on `N,S,E,W` toggles `debug` on, a second matching `Submit` toggles it off, a non-matching queue leaves `debug` unchanged, and the cheat turn resolves as a normal turn (ship back at start, fuel and oxygen each −1, turn +1) via the existing execution helpers.
- [x] 1.4 Verify with tests that `Submit` on the cheat queue does nothing to `debug` when the game is not playing (title/help/result) or a turn is executing.

## 2. Draw payload

- [x] 2.1 Add `type alias DebugView = { seed : Int, x : Int, y : Int }` and `debug : Maybe DebugView` on `FrameView` in `src/Main.elm`; populate it in `drawView` as `Just { seed = model.seed, x = model.ship.x, y = model.ship.y }` when `model.debug` is true and the screen is `ScreenPlaying` or `ScreenResult`, otherwise `Nothing`; verify with tests that `drawView` returns `Nothing` for a fresh model, `Just` with the run seed and ship coordinates when `debug = True`, updates after a move, and is `Nothing` on `ScreenTitle` and `ScreenHelp`.

## 3. Canvas rendering

- [x] 3.1 In `src/port.js`, draw a top-left debug panel when `frame.debug` is present: a `menuBg` box with a `menuBorder` outline containing `SEED <seed>` and `X:<x> Y:<y>` lines in the bitmap font, drawn after the HUD bar/tile menu and before `drawScreen`; verify with `devenv shell --no-tui -- build` that the bundle builds, and check in the dev server that the panel is readable in wide and narrow layouts and dimmed under the result panel.
- [x] 3.2 Verify in the dev server that the panel does not change pointer behaviour: clicks and hover over the panel area still act on the world tile underneath, and HUD/menu/screen buttons still respond normally.

## 4. Integration

- [x] 4.1 Run `devenv test` and `devenv shell --no-tui -- build`; verify all existing and new tests pass and the bundle builds.
- [x] 4.2 In the dev server, play through the cheat code end to end: queue `N, S, E, W` from the HUD, submit, see the panel appear with the run seed and start coordinates, move the ship and see the coordinates update, start a new run and confirm the panel persists with the new seed, then repeat the code to hide it.
