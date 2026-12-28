# Tasks

## 1. Outline contains only actionable tiles

- [x] 1.1 In `src/Main.elm`, simplify `outlineCells` to the union of the reachable BFS keys and the existing `clickable` set (known mineable ring tiles with a fitting `laserCommit`), removing the `joins`/`seeds`/`flood` helpers so connected known blocked tiles no longer join the outline; verify with `devenv test` that the mineable in-range/out-of-range outline tests still pass and that `bordersForCells` is unchanged.
- [x] 1.2 Rewrite the `outline closes around known debris` test in `tests/GameTest.elm` to assert the debris tile is outside the outline (edge present on the reachable side facing it, no edge on its far face) and rewrite the multi-tile debris cluster test to assert the cluster's outer face is not drawn; verify with `devenv test`.
- [x] 1.3 Run `openspec validate reach-outline-excludes-debris` and confirm the delta is valid; verify the full `devenv test` suite and `devenv shell --no-tui -- build` pass.
- [x] 1.4 In `src/Main.elm`, wrap `outlineCells` in a `fillHoles` flood so tiles outside the outline region but enclosed by it join the boundary set and draw no inner contour; add a test in `tests/GameTest.elm` for a known rock enclosed by reachable tiles (no edge on any of its sides, outer edge still drawn); verify with `devenv test` and `devenv shell --no-tui -- build`.
