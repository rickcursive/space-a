# Tasks

## 1. Reachable outline closes around obstacles

- [x] 1.1 In `src/Main.elm`, change the outline cell set used by
  `reachableBorders` so it contains the reachable BFS keys plus every known
  blocked tile transitively connected (orthogonal flood fill over
  `blocked model`) to those reachable tiles; drop the `skipNeighbour` argument
  from `bordersForCells` so every side whose neighbour is outside the set is
  emitted. Verify with `devenv test`: the existing outline tests for the radius
  still pass except `outline skips edges next to known debris`, which now needs
  the rock-facing edge present.
- [x] 1.2 Update the `outline skips edges next to known debris` test in
  `tests/GameTest.elm` to assert the closed outline (edge present at the rock
  face, no edge between rock and reachable tile) and add a test with a
  multi-tile blocked cluster asserting the outline runs along the cluster's
  outer face and cuts out a tile behind it. Verify with `devenv test`.

## 2. Mineable tiles in the reachable highlight

- [x] 2.1 In `src/Main.elm`, add the known mineable tiles that are clickable
  right now (those for which `laserCommit` returns a fitting action list for
  `reachableCells model`) to the outline cell set computed for
  `reachableBorders`. Verify with a new test in `tests/GameTest.elm`: a known
  mineable tile in range has no outline edge on its outer face, and one out of
  range is cut out like a rock; `devenv test` passes.
- [x] 2.2 Add a test confirming the reachable highlight still treats a
  mineable tile as blocking for movement and selection of an unreachable tile
  behind it is unchanged. Verify with `devenv test`.

## 3. Direct click on a reachable mineable tile

- [x] 3.1 In `src/Main.elm` `tapTile`, when no ability is armed and the tapped
  tile is a known mineable tile, try `laserCommit model world (reachableCells
  model)` and append the returned actions when present; otherwise keep the
  current no-op behaviour. Verify with new tests in `tests/GameTest.elm`:
  clicking an adjacent known mineable tile appends only `Laser`; clicking a
  distant one appends path moves plus `Laser`; clicking an out-of-range one
  appends nothing.
- [x] 3.2 Verify the queued `Laser` is an ordinary queue action (Undo removes
  it, submit resolves moves then `Laser` then tick) and that armed-Laser tap
  behaviour and the tutorial script are unchanged. Verify with `devenv test`
  and `devenv shell --no-tui -- build`.

## 4. Spec verification

- [x] 4.1 Run `openspec validate --strict` from the worktree and confirm the
  change passes, and `devenv test` + `devenv shell --no-tui -- build` are
  green.
