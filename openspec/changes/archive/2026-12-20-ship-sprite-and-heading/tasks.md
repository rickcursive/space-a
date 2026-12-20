# Tasks

## 1. Heading state in the model

- [x] 1.1 Add a 4-way heading type (N/E/S/W) and `heading` field to `Model` (`src/Main.elm:231-249`), initial East (toward the station); verify with a test that `init` has heading East.
- [x] 1.2 Update `heading` in `stepWithEvents` for `Moved from to` (from `movesBetween from to`) and `Bumped target` (from `model.ship` toward `target`), leaving it unchanged on `Scanned`/`Salvaged`/`Ticked`; verify with tests for a move East, a move North, a bump, and a scan.
- [x] 1.3 Expose `shipHeading : String` and `thrusting : Bool` (true during `MovePhase` and `BumpPhase`) on `DrawView` in `drawView` (`src/Main.elm:1498-1790`); verify with tests that `drawView` reports East and `thrusting == False` at rest, and the move direction with `thrusting == True` during a move and a bump phase.

## 2. Rocket sprite in the renderer

- [x] 2.1 In `src/port.js`, add a 16x16 nose-up rocket mask (light hull, mid/shadow tones, cyan canopy, red stripe, dark 1px outline) and tone map, precompute its 90/180/270 rotations, and replace the two `fillRect` calls at `src/port.js:758-764` with a `drawMask` of the rotated mask chosen by `view.shipHeading`; verify with a probe script that every rotation is 16x16 and that East points right.
- [x] 2.2 Add a 16x16 thruster flame mask (amber/orange tones) drawn below the hull only when `view.thrusting`, with a 2-frame flicker driven by time; verify the flame is absent at rest and present during a move phase in the dev server.
- [x] 2.3 Verify the ship reads clearly against empty space, station, debris, oxygen, fuel and path arrows at 2x and 3x scale in `devenv shell --no-tui -- dev`.

## 3. Verification

- [x] 3.1 Run `devenv shell --no-tui -- build` and `devenv test` and confirm the build succeeds and all tests pass.
