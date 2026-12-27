# Tasks

## 1. Queue-end tap cycle

- [x] 1.1 In `src/Main.elm` `tapTile`, add a branch for a tap that resolves to a zero-length path on a non-empty queue with nothing armed: inspect the last queued action and cycle `Scan` -> `Ping` (replace), `Ping` -> drop, anything else -> append `Scan` when a slot is free; verify the queue-end cycle tests in `tests/GameTest.elm` pass after 1.4
- [x] 1.2 Add GameTest tests for the cycle: moves only -> Scan -> Ping -> moves only, no free slot blocks adding Scan/Ping but Scan -> Ping still works, cycling back frees the slot, earlier requests untouched, empty-queue ship tap unchanged, armed tap commits the ability instead of cycling, taps while executing ignored, cycled ability resolves in queue order; verify `devenv test` passes
- [x] 1.3 Verify existing navigation and ability tests (`tests/GameTest.elm` tile navigation, ability bar, tutorial) still pass with the new branch, adjusting only tests that assumed a no-op queue-end tap; verify `devenv test` passes

## 2. Queued ability icon flight

- [x] 2.1 In `src/Main.elm` add a transient model list of in-flight queued ability icons (kind, target tile, age) with an `iconFlyDuration = 250` ms, aged in `stepFrame` and dropped once the age reaches the duration, following the pickup-log pattern; verify build compiles with `devenv shell --no-tui -- build`
- [x] 2.2 Emit a flight whenever Scan, Ping or Laser enters the queue through a tile tap (armed commit with path, in-place armed commit, and the queue-end cycle to Scan/Ping), and drop flights whose queued ability is gone when Undo or the cycle removes it; verify new GameTest tests assert a flight is present after each commit path and gone after Undo / cycle back to moves only, and `devenv test` passes
- [x] 2.3 Expose `iconFlights` on `FrameView` (kind, camera-relative tile-centre screen x/y, progress 0..1) computed like `logFlights`; include the list in `animating` and in `isIdleFrame` so the RAF loop keeps stepping while a flight is in progress; verify a GameTest frame test shows the flight present with progress advancing and `animating` true
- [x] 2.4 Draw the flights in `src/port.js`: for each flight, draw its 9x9 icon mask centred on the target tile with a cell size shrinking from `floor(3 * tileSize / 9)` logical px (three tiles across) to 1, after the HUD pass so it is not clipped; verify with `devenv shell --no-tui -- build` and a manual visual check of a queued Scan, Ping and Laser

## 3. Integration check

- [x] 3.1 Run `devenv test` and `devenv shell --no-tui -- build`; confirm the suite passes and the build succeeds
- [x] 3.2 Run `openspec validate queued-action-cues --strict`; confirm no errors

## Workflow follow-up

- Archive the change after review and implementation, syncing the tile-navigation and ability-bar deltas in the same commit.
