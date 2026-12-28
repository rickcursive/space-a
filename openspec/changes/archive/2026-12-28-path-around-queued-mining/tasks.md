# Tasks

## 1. Path-finding exemption for queued lasers

- [x] 1.1 In `src/Main.elm` make `blocked` return `False` for a known mineable tile when `model.queue` holds a `Laser` targeting that tile (e.g. a `queuedLaserTargets : Model -> Set ( Int, Int )` helper used only in `blocked`), leaving `blocksMovement` and `moveWithEvents` untouched; verify `devenv shell --no-tui -- build` succeeds
- [x] 1.2 In `tests/GameTest.elm` add tests that a queued `Laser` on a known mineable tile makes it reachable and routable through (reachable highlight, `pathActions`, hover path, and `outlineCells` including the tile); verify with `devenv test`
- [x] 1.3 In `tests/GameTest.elm` add tests that an armed-but-unqueued `Laser` leaves the tile as an obstacle, that the exemption ends after the turn resolves without exhausting the tile, and that a move after a non-exhausting queued `Laser` still bumps at resolution; verify with `devenv test`

## 2. Integration check

- [x] 2.1 Run `devenv test` and `devenv shell --no-tui -- build` and confirm existing path, mining, outline and tutorial tests still pass

## Workflow follow-up

- Archive the change after review and sync the `tile-navigation` spec.
