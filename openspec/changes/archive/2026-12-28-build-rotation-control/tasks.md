# Tasks

## 1. Model and placement rotation

- [x] 1.1 Add `PlacedPart` (`kind`, `rot`) and change `Model.placed` to `Dict (Int, Int) PlacedPart`; change `partAt` to return the stored kind; fix every compile site; verify with `devenv test` (existing freighter-build tests compile and pass with rotation 0 defaults)
- [x] 1.2 Add `buildRot : Int` to the model (default 0, reset on new run and restore) and a `RotatePart` msg that cycles it `mod 4` while `buildMode` is true and changes nothing otherwise; verify with new unit tests around `RotatePart` in and out of build mode
- [x] 1.3 Store `buildRot` when `placePart` inserts a part (`{ kind = kind, rot = model.buildRot }`); verify a placed part keeps its rotation after later `RotatePart` messages

## 2. Tile code and persistence

- [x] 2.1 Encode a placed part as `8` + hex char `rot * 4 + kindIndex` in `cellCode`; verify rotation 0 emits the existing `80`..`83` codes and a rotated part emits a distinct char (update the "encodes as code 8 plus its kind digit" test and the tile-string tests)
- [x] 2.2 Bump `saveVersion` to 6 and encode/decode `placed` as `[x, y, kindId, rot]` with tolerant 3-element decode; verify with a save round-trip test preserving several rotations and the existing old-version rejection test updated to version 6

## 3. HUD views and dispatch

- [x] 3.1 Add `rot` to `HudView` (buildRot) and `BuildPreviewView`; populate in `buildView`/`buildPreviewAt`; verify with drawView tests asserting `hud.rot` and `buildPreview.rot` follow `RotatePart`
- [x] 3.2 Route `hudMessage "rotate"` to `RotatePart`, send `keyAction "rotate"` from `R` and handle it only in build mode in `KeyAction`; verify with `hudMessage` and `KeyAction` tests including `R` outside build mode doing nothing

## 4. Port rendering: rotation, catalogue, rotate button

- [x] 4.1 Extend `drawFreighterPart` with a `rot` argument: rotate the mask sample, keep `links` clamp/bevel screen-space and reclassify `l`/`d` by screen half-tile; decode `rot` and `kind` from the tile second char in the tile layer and build preview; verify by running the build and checking a rotated engine connects to a neighbour on all seams (manual browser check), plus the tile-layer decode unit-testable in Elm
- [x] 4.2 Redraw `drawPartButton` with digit + real 16x16 rotated sprite + scrap price and no name; update `partW` and the narrow-HUD button height; verify the narrow-window layout test still finds every catalogue control inside the HUD bar and hit-testable (add a test if the layout test only covers the old width)
- [x] 4.3 Add the icon-only rotate button left of `SUBMIT` in `hudLayout` (build mode only), reserve its width in `reserveSubmit`, draw it with a rotate-arrow glyph and route its label through `hudAction`; verify in the browser (icon drawn, click cycles rotation, absent in ship view) and with a test asserting the `rotate` label maps to `RotatePart`
- [x] 4.4 Run `devenv test` and `devenv shell --no-tui -- build`; verify both succeed with no Elm compile warnings/errors
