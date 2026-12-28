# Tasks

## 1. Ice durability

- [x] 1.1 Branch `initialCycles` by tile kind: mineable debris stays `1 + modBy 3 h`, ice becomes `2 + modBy 4 h` (2-5); keep the static ring overrides (ring ice 3, ring debris 2); verify with a test that ice cycles are within 2-5 across seeds and tiles, and that the same seed gives the same cycles
- [x] 1.2 Verify the existing mining tests for debris cycles (1-3), exhaustion and tile-string rendering still pass after the `initialCycles` change

## 2. Ice yield rules

- [x] 2.1 Replace the single-enum outcome from `yieldFor` with a record outcome carrying part, oxygen and fuel amounts; verify tests cover mineable debris 50% 1 scrap, non-mineable debris all zeros, and determinism from seed, coordinate and hit index
- [x] 2.2 Implement ice yields: hits 0 and 1 grant +1 oxygen and +4 fuel; hit >= 2 grants a deterministic fuel 1-4 and oxygen 0-1; the hit that exhausts the ice tile (last cycle) also grants +1 scrap; verify tests assert the first two fixed hits, the later varied ranges, that ice never yields zero fuel, that only the exhausting hit grants scrap (including the ring ice's third hit), and that the ring ice follows the same rule (fixed first two hits, rolled third)
- [x] 2.3 Apply the record outcome in `laserWithEvents`: add each positive amount to parts/oxygen/fuel and further gains; verify a test that one laser hit subtracts one cycle and adds both oxygen and fuel for the fixed ice hits

## 3. Feedback for two-resource hits

- [x] 3.1 Update the laser cue view and `src/port.js` `drawCue` to carry and draw a list of gains (fuel and oxygen side by side / stacked), skipping zero amounts; verify the draw payload test and JS renders without errors via `devenv shell --no-tui -- build`
- [x] 3.2 Update the fuel/oxygen HUD flash to fire for each gauge the outcome yields into; verify the flash test covers an ice hit flushing both fuel and oxygen
- [x] 3.3 Log each yielded resource as its own entry (one ice hit can append a fuel entry and, when oxygen > 0, an oxygen entry, plus a scrap entry on the exhausting hit), keeping the 5-entry cap and flights; verify pickup log and flight tests for a two-resource hit, for a 0-oxygen roll and for an exhausting ice hit adding a scrap entry

## 4. Integration

- [x] 4.1 Update the tutorial-related mining tests to the new values (ring ice gives 1 O2 + 4 fuel on the first two hits, rolled fuel/oxygen plus 1 scrap on the third) and verify tutorial tests still pass
- [x] 4.2 Run `devenv test` and `devenv shell --no-tui -- build` and fix any remaining test or compile failures

## Workflow follow-up

- Archive the change after implementation and review.
