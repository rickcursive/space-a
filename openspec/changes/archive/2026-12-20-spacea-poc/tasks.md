# Tasks

## 1. Tooling and scaffold

- [x] 1.1 Add Elm toolchain to `devenv.nix` (`languages.elm.enable = true`, `elm-test-rs`, build/static server) and verify `devenv shell` provides `elm`, `elm-test`, `elm-format`; update `docs/setup.md` / `AGENTS.md` if commands changed
- [x] 1.2 Scaffold the Elm application (`elm.json`, single `src/Main.elm`, one `tests/` file) with the game dependencies and verify `elm make src/Main.elm --output=main.js` succeeds
- [x] 1.3 Add the browser entry (`index.html`, `src/port.js`) and a dev/serve command in `devenv.nix`; verify the page loads and renders a placeholder canvas

## 2. World grid and tile generation

- [x] 2.1 Implement `Coord`, `Seed`, and the pure tile hash `tileAt : Seed -> Int -> Int -> Tile` covering tile kinds and salvage resources; verify unit tests for same-seed equality, different-seed divergence, and kind validity pass
- [x] 2.2 Implement fixed station placement relative to the start and verify the station coordinate test passes; add tests for debris blocking and empty-space passability
- [x] 2.3 Add coordinate uniqueness and determinism tests to the single test file; verify `elm-test` passes

## 3. Fog of war

- [x] 3.1 Implement the visibility model (`unseen` / `visited` / `scanned`) and the visited set; verify tests for start state, marking visited, and visited persistence pass
- [x] 3.2 Implement `Scan` revealing the eight neighbours and recomputing temporary scanned tiles; verify scan ring test and fade-on-leave test pass

## 4. Turn queue and world tick

- [x] 4.1 Implement the action queue (`List Action`, limit N) with add, remove, and submit; verify queue editing tests and the N-limit test pass
- [x] 4.2 Implement `submit` folding queued actions in order over the model; verify the resolution-order test passes
- [x] 4.3 Implement world tick hooks (fuel -1, oxygen -1, floor at 0) and one tick per submit; verify tick and floor tests pass
- [x] 4.4 Implement win/lose evaluation in the resolve -> tick -> check order; verify docking-win, fuel-loss, and oxygen-loss tests pass

## 5. Rendering and HUD

- [x] 5.1 Implement the outgoing Canvas 2D port with a compact viewport payload and a JS renderer using integer scaling, `imageSmoothingEnabled = false`, tile palette, ship, station, and fog overlay; verify the browser renders the starting view
- [x] 5.2 Implement the elm-css HUD showing action queue, fuel, oxygen, turn, and game status, with controls to add/remove actions and submit; verify the HUD reflects state changes after a submit
- [x] 5.3 Add a sprite-sheet placeholder or palette layer behind the renderer interface; verify tiles and sprites are crisp at the chosen scale

## 6. Integration and docs

- [x] 6.1 Run the full test suite and `elm make`; verify they pass
- [x] 6.2 Play the PoC end-to-end in the browser: plan a full queue, submit, observe fog/tick, find salvage, dock, and trigger both lose conditions; verify each behavior matches the specs
- [x] 6.3 Update `AGENTS.md` / `docs/setup.md` with the run/test commands if they changed, and verify the documented commands work
