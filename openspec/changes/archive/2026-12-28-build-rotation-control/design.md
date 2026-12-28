# Design

## Context

Build mode already has a part catalogue (`buildPartViews` / `HudView.buildParts`, drawn by `drawPartButton` in `src/port.js`) and immediate placement (`placePart` → `placed : Dict (Int, Int) PartKind`). Freighter sprites are 16x16 char masks (`freighterMasks`, indexed by kind digit) drawn through `drawFreighterPart(x, y, kindDigit, links)`, where `links = { n, e, s, w }` fuses rims at draw time from neighbouring `8` tiles in the 2-char-per-tile world tile string (`cellCode` in `src/Main.elm` emits `8` + kind digit). Nothing carries an orientation, and the catalogue draws 9x9 HUD icons (`freighterIcons`) plus the part name.

Constraints: the HUD is a single logical-pixel canvas layout shared by drawing and hit-testing (`hudLayout`); narrow windows (`hudHeight` 88, `bh` 14) wrap the action row; tile strings are consumed by world layer, minimap and map with a fixed 2-char stride; save format is versioned (`saveVersion = 5`).

## Goals / Non-Goals

**Goals:**
- One global build rotation (N/E/S/W) carried by the model and shown in catalogue + world preview.
- Real 16x16 world sprites in the catalogue controls (rotated), no part name text.
- Placed parts remember the rotation, render rotated, keep fusion seams and top-left lighting.
- Minimal disruption to the 2-char tile stride and HUD hit-testing.

**Non-Goals:**
- Per-part kinds of rotation, per-kind remembered rotation, visual variants/skins.
- Rotating the fusion silhouette logic (links stay screen-space).
- Persisting the in-progress build rotation in the save.

## Decisions

### Orientation is one model field, not per-part state
`Model.buildRot : Int` (0=N, 1=E, 2=S, 3=W; default 0), cycled by a new `RotatePart` message. `HudView.rot` and `BuildPreviewView.rot` expose it to the port. Alternatives: per-kind rotation dict (more state, no benefit since the player rotates the whole build mode) or per-placed-part editing (out of scope).

Reason for global: the player usually lays a run of same-facing parts, and a single control in the HUD is discoverable and testable.

### Placed parts store `{ kind, rot }`
`placed : Dict (Int, Int) PlacedPart` with `type alias PlacedPart = { kind : PartKind, rot : Int }`. `partAt` returns the kind as before; tile resolution keeps `FreighterPart kind`. Rotation is fixed at placement and never retro-updated. Alternatives: a second parallel dict `placedRot` (two dicts to keep in sync), or a separate tile constructor `FreighterPart kind rot` (touches every pattern match on `Tile`). The record keeps `Tile` unchanged and confines churn to the placed-dict helpers.

### Tile code stays 2 chars: second char encodes kind + rotation
`cellCode` for a part emits `8` + one hex char from `"0123456789abcdef"` at index `rot * 4 + kindIndex` (kindIndex is the existing `partKindDigit` 0..3). Rotation 0 reproduces today's `80`..`83`, so default/north tiles are byte-identical to the current format and the 2-char stride, minimap/map cell code and the `"8"` neighbour test in the port need no layout change. Port decode reads the second char: `kind = v % 4`, `rot = v >> 2`.

Alternative rejected: lengthening a part tile to 3 chars — impossible with a fixed stride without changing the whole string and every `i += 2` loop and length assertion.

### Rotation is applied at draw time in screen space, over the fusion clamp
`drawFreighterPart(x, y, kindDigit, links, rot)` computes the rotated mask sample, then applies the existing screen-space `links` clamp and bevel on the result. The border of the rotated mask still borders the tile edge, so a rotated part fuses with its neighbours exactly as an unrotated one does; the renderer never needs to rotate `links`.

### Lighting stays top-left on screen
The masks bake light (`l` highlight, `m` mid, `d` shadow) relative to the unrotated sprite; a 90° turn would move highlights to the wrong corner. After rotation, `l` and `d` pixels are reclassified by their screen position: an `l` pixel in the bottom-right half (`r + c >= 15`) drops to `m`, and a `d` pixel in the top-left half rises to `m`. Detail glyphs (`c`, `a`, `b`, `o`) are untouched. This keeps the designed bevel/outline look without authoring rotated variants. This is draw-time pixel work in `src/port.js`, so it is checked in the browser rather than by the Elm tests.

### Catalogue controls draw the real sprite at 1:1
`drawPartButton` calls `drawFreighterPart` with the tile's 16x16 size, `links = {}` and `HudView.rot`; digit, scrap glyph and price stay, the name text and the 9x9 `freighterIcons` path in the HUD go. The sprite id is looked up from the layout item's `part` field (the plain kind id), not `kind` (which holds the `part:hull` control label) — reading the label made every control draw the same hull sprite. In the tall HUD (`bh` 24) the sprite fits inside the current button; in the narrow HUD (`bh` 14) part buttons use their own minimum height (`partH = max(bh, 18)`) and the wrap rows accumulate per-row heights instead of assuming one uniform height. `partW` shrinks to `key + sprite + price + padding` since the name is gone.

### Rotate control sits left of `SUBMIT`
A round, icon-only button (`kind: "rotate"`, internal label `"rotate"`, same 15x15 circular mask geometry and shading as the round `SUBMIT` button — blue tint instead of red — with a white counter-clockwise round-arrow glyph) sits immediately left of `SUBMIT` at the same size, present only in build mode. `reserveSubmit` for the catalogue wrap includes the rotate slot so the catalogue never wraps under it. Hit-testing reuses `lastHud.buttons`; `hudMessage "rotate"` maps to `RotatePart`; keyboard `R` sends `keyAction "rotate"`, handled only while `buildMode` is active.

### Save version 6
`saveVersion` 5 → 6; `placed` entries become `[x, y, kindId, rot]`. The decoder accepts a 3-element entry as rotation 0 (tolerant read) while the version check still rejects older save versions outright, matching existing persistence behaviour. `buildRot` is transient and resets to 0 on restore, like `armedPart`.

## Risks / Trade-offs

- **Widespread `placed` type change** (`Dict (Int,Int) PartKind` → `PlacedPart`): every reader/writer (tile resolution, placement checks, encoder/decoder, pathing, station glide, tests) must be updated. Mitigation: change the alias first, let the compiler list every site; existing tests that insert `Hull` directly get `{ kind = Hull, rot = 0 }`.
- **Narrow HUD height** (88 logical px) with taller part buttons and wrapped rows: verified by walking the laid-out hit regions at 1280x720, 640x360 and 390x844 — every catalogue control, the rotate button, `PLACED` and `SUBMIT` are inside the bar and hit-testable, with the catalogue wrapping to a second row on phone width. Watch this if the row gap or sprite size grows.
- **Rotated asymmetric masks** (engine nozzles, cargo panels) change their silhouette at E/S/W; the fusion clamp samples the rotated mask border, so a rotated engine still connects at seams — visually verify, not just unit-test.
- **Shading reclassification** (`l`/`d` by half-tile) is a heuristic; a rotated mask could show mid-tone edges on a side that was previously highlighted. Acceptable for pixel art; revisit only if it reads flat.
- **Key conflict**: `R` is currently unused; ensure it is inert outside build mode and does not fire with modifiers (`ctrl/meta/alt` are already filtered in the key handler).

## Migration Plan

No data migration beyond the save version bump: incompatible-version saves are ignored per the existing tolerant-storage requirement, and old runs restart from the title screen. Rollback is reverting the change; tile strings with rotation still decode as `8` tiles in the port only after the port update, so Elm and port ship together as one bundle.
