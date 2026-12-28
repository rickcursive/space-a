# Tasks

## 1. Elm damage-state encoding

- [x] 1.1 In `src/Main.elm` change `cellCode`'s mineable branch so the second tile-string character is `0` when `hitsOn model.mined c == 0` and `String.fromInt (remainingCycles model.seed model.mined c tile)` otherwise; verify with new tests in `tests/GameTest.elm` that unhit `ringMineableCell`/`ringIceCell` encode `60`/`70` and after one hit `62`/`71`
- [x] 1.2 Add `tests/GameTest.elm` cases proving two unhit mineable tiles of different initial cycles encode the same `60`/`70`, that each remaining count `1`-`4` encodes its digit, and that a mined-out tile resolves to empty (`1x`); verify with `devenv test`

## 2. Renderer damaged sprites

- [x] 2.1 Add four hand-drawn 16x16 damaged debris masks (`damagedDebrisMasks` keyed `1`-`4`, with a matching gold ore seam mask) and four damaged ice masks (`damagedIceMasks` keyed `1`-`4`), keyed by remaining hits so state `4` is a lightly chipped shell and state `1` a small remnant, in `src/port.js`; verify by changing `drawMineableDebris(x, y, variant, state)` and `drawIce(x, y, state)` to pick intact at `state === 0` and the damaged mask otherwise, and mirror the masks in a small manual side-by-side check (or a pixel-count sanity check) that state `1` has fewer filled pixels than state `4` and both fewer than intact
- [x] 2.2 Confirm `renderTileLayer` passes the second tile-string digit to `drawMineableDebris`/`drawIce` unchanged and that the tile layer cache key changes when a tile's state digit changes (a hit re-renders the layer); verify with `devenv shell --no-tui -- build`

## 3. Integration check

- [x] 3.1 Run `devenv test` and `devenv shell --no-tui -- build` and verify the full suite and the build pass, including the tile-string encoding tests and the untouched/durability-independence scenario
