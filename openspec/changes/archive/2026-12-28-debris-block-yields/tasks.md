# Tasks

## 1. Mineable debris durability

- [x] 1.1 Branch `initialCycles` by tile kind: mineable debris becomes `2 + modBy 4 h` (2-5, same `hash seed c.x (c.y + 101)`), ice keeps its 2-5 range; keep the static ring overrides (ring ice 3, ring debris 2); verify with a test that debris cycles are within 2-5 across seeds and tiles and that the same seed gives the same cycles
- [x] 1.2 Verify the existing mining tests for ice cycles, exhaustion and tile-string rendering still pass after the `initialCycles` change

## 2. Mineable debris yields

- [x] 2.1 Ensure the hit outcome carries a scrap/part amount (the record outcome from `ice-block-yields` if it has landed, otherwise add the amount field) and verify the cue and log builders use the outcome's part amount instead of the fixed 1; verify tests cover mineable debris 1 scrap on hits 0 and 1, 0-1 scrap on hits >= 2 from the existing roll, and determinism from seed, coordinate and hit index
- [x] 2.2 Implement the exhausting-hit bonus in `yieldFor`: when `hitIndex + 1 >= initialCycles seed c`, add 1 scrap to the hit's roll; drop the ring-debris special case (it follows the general 2-cycle rule); verify tests assert the exhausting hit yields +1 over its roll (so 2 scrap on the ring debris second hit), that a non-exhausting later hit adds no bonus, and that non-mineable debris yields nothing
- [x] 2.3 Apply an outcome with scrap 0, 1 or 2 in `laserWithEvents` (parts increase by the outcome's part amount, log entry carries that amount); verify a test that one laser hit on mineable debris adds 1 or 2 scrap to the model and logs a single entry with that amount

## 3. Feedback and tutorial

- [x] 3.1 Render a `+2 SCR` floating cue and log entry when a debris hit grants 2 scrap (cue and log already use `amount`; verify the draw payload and `src/port.js` text use it, and `devenv shell --no-tui -- build` succeeds)
- [x] 3.2 Update the tutorial-related mining tests to the ring debris rule (hit 0 gives 1 scrap, hit 1 gives 2 scrap; the scrap cue after the first hit and the two-click Submit step still hold) and verify tutorial tests pass

## 4. Integration

- [x] 4.1 Run `devenv test` and `devenv shell --no-tui -- build` and fix any remaining test or compile failures

## Workflow follow-up

- Rebase onto `ice-block-yields` if that change lands first, keeping this design's debris branch and ring-debris rule.
- Archive the change after implementation and review.
