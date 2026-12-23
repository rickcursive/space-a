# Design

## Context

See `proposal.md` — Why. Relevant current state in `src/Main.elm`:

- The station is a 2x2 footprint (`stationCells`, `onStation`), and every docking check reads `onStation`: `arrivedAtStation before after = onStation after.ship && before.ship /= after.ship` (`src/Main.elm:3039`), `evaluate`, `submit` and `finishPhase` (`src/Main.elm:3545`).
- The game runs turns through the frame-driven executor (`beginExecution` → `startNextPhase` → `finishPhase`): `startNextPhase` truncates `remaining` when `arrivedAtStation model stepped` and runs the tick last; `finishPhase` on `TickPhase` opens `ScreenStation` when `onStation model.ship`.
- `submit`/`resolve` is the synchronous mirror of the same rules.
- Existing station-to-station coverage (`tests/GameTest.elm:916`) only calls `submit`; frame-driven docking tests (`tests/GameTest.elm:1117`, `tests/GameTest.elm:3014`) always arrive from off the footprint `(15, 0)`. No test drives the real input flow (`ScreenAction "undock"` → `HoverTile`/`TapTile` → `Submit` → `Frame` ticks) for a move between two station tiles.

## Goals / Non-Goals

**Goals:**
- A move between two different station tiles, submitted and executed by the frame-driven loop, stops the queue, ticks once, refills oxygen and shows the station screen — without the ship leaving the footprint first.
- The synchronous and frame-driven paths agree on that outcome.
- The behaviour is locked by tests that exercise the frame-driven path and the real input order.

**Non-Goals:**
- No change to the footprint, the station menu, undocking, the glide work in `.worktrees/station-tow`, or the save format.

## Decisions

- **Docking trigger stays one predicate.** Keep `arrivedAtStation before after` as the only "this move lands on the station" test, used by both `resolve` and `startNextPhase`, and keep `finishPhase`'s `onStation model.ship` check as the single point that opens `ScreenStation` after the tick. No second station-stop rule in `stepWithEvents`/`previewStep`.
  - Alternative: special-case "from station tile to station tile" in `stepWithEvents`. Rejected: the delivery path already goes through `arrivedAtStation`; a second rule would diverge from `submit`.
- **Regression tests run the frame-driven executor, not only `submit`.** Drive `update Submit` followed by `update (Frame t)` steps until `exec == Nothing`, for a move `(16,0) → (17,0)`, `(16,0) → (16,1)`, `(17,0) → (17,1)` and `(17,1) → (16,1)`, asserting the queue stops after the move, one tick runs, and `screen == ScreenStation` with the ship on the destination tile. Also add an input-order test: undock (`ScreenAction "undock"`), hover and tap the adjacent station tile via `HoverTile`/`TapTile` in viewport coordinates derived from the camera, then `Submit` and frames; the station screen must open.
  - Alternative: extend only the `submit` tests. Rejected: `submit` already passed while the browser flow was reported broken, so the gap is the frame-driven/input path.
- **Shared helper for the frame loop in tests.** Reuse the existing `runUntilExecEnd` style present in `stationTests`/`gameFlowTests` rather than adding a new test harness.

## Risks / Trade-offs

- [Symptom not reproduced in an isolated replay of `elm.js` + `src/port.js` driving the same frame-driven flow] → The code path is covered by the new frame-driven tests; if the browser still shows the old behaviour, verify the page is serving a fresh `elm.js` build (the 2x2 station commit changed the docking predicate) before chasing further logic.
- [In-flight `station-glide` work in `.worktrees/station-tow` moves the station anchor and rewrites `arrivedAtStation` to `onStationAt after.stationAnchor after.ship && before.ship /= after.ship`] → Keep this change's predicate shape and tests compatible; rebase whichever lands second and run `devenv test`.

## Migration Plan

1. Add the frame-driven station-to-station regression tests (they should expose any divergence in `startNextPhase`/`finishPhase`).
2. Fix the docking trigger where the tests fail, keeping one shared predicate.
3. Run `devenv test` and `devenv shell --no-tui -- build`; manual browser pass: dock, undock, move right into the next station tile, confirm the station menu re-opens.

Rollback: revert the single change commit; no save or data format changes.
