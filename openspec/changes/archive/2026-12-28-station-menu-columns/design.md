# Design

## Context

See proposal.md - Why. The station screen is currently one `StationLayout` record (`box`, `title`, `stats`, `rowLabels`, `rowLevels`, `rowEffects`, `buttons`, `separators`) built in `stationLayout` with a six-tier `StationMetrics` picker, drawn in `src/port.js` `drawScreen` (station branch) as text rows plus `drawButton` buy buttons. The building blocks the new design reuses already exist in `src/port.js`: `drawGauge` (fuel/O2 gauges, `cells` 10 wide, 6 narrow), `drawMask` with `fuelMask`/`oxygenMask`/`scrapMask` + their colour maps, `drawScanIcon` (9x9 ring), the HUD queue slot cells, and `drawButton`. Geometry is computed in Elm so tests can assert hit rects and alignment; `port.js` only draws what the layout describes.

Logical panel width: 416 px at 1280x720 (scale 3), 192 px at 390x700 (scale 2). Phone width is the binding constraint: three rows of `sprite + gauge + amount + level + pill` do not fit side by side at 192 px, so the phone layout stacks the gauge block and drops the amount only if a tier cannot fit (see Risks).

## Goals / Non-Goals

**Goals:**
- One `StationLayout` shape that describes the header wallet, the four reused-view rows (fuel, oxygen, action slots, scanner) and the footer, all inside the existing tier-fitting mechanism.
- All geometry (row rects, pill rects, header/body/footer padding) computed in Elm; `port.js` stays a pure painter using existing draw helpers.
- Existing action ids unchanged (`refuel`, `undock`, `upgrade:<track-id>`), so `ScreenAction` handling, saves and tests of the game rules do not change.
- All four tracks and every price visible at any window size, with no text stat strip.

**Non-Goals:**
- New sprites (slots row keeps the `Q` label + existing slot cells; no new glyphs).
- Renaming the Elm/JSON field `parts` to `scrap` (it stays internal; only user-facing strings and specs say scrap).
- New upgrade tracks or future ping/laser rows (the row shape is prepared for them).
- Hover/tooltip states, animations, or a scrolling station panel.

## Decisions

### Layout as three named sections instead of generic text rows

`StationLayout` becomes:

```
StationLayout
  box, title : Rect / PlacedText
  wallet     : Maybe PlacedWallet      -- x, y, count (scrap glyph drawn at x)
  rows       : List StationRow          -- fuel, o2, slots, scanner (in this order)
  buttons    : List PlacedButton        -- buy targets + refuel + undock
```

- `StationRow = { id, kind ("fuel" | "oxygen" | "slots" | "scan"), rect, sprite : Maybe Rect, gauge : Maybe StationGauge, amount : Maybe PlacedText, level : PlacedText, pill : PlacedButton }`; the scanner row uses `sprite` for its icon and has no gauge or amount.
- The panel is three padded sub-views: header (title + wallet), body (the rows), footer (buttons), separated by 1 px lines; each measures its padding from the inner edge of the 1 px container border.
- The pill is the button: `PlacedButton` with an extra `price : Maybe Int` (`Nothing` = `MAX`) so port.js draws the glyph + number and nothing else has to know when to hide it.
- The row `rect` and the pill share the same action id (`upgrade:<id>`); the whole row (`rect`) is registered as a hit area in `buttons`, with the pill drawn inside it, so tapping anywhere on a row buys. Decision: emit one `PlacedButton` per buy control whose rect is the whole row; the pill is drawn by the painter at a fixed offset inside it from `price`. That keeps `inside()` and click-outside-does-nothing unchanged.

### Reused views are drawn from layout primitives, not embedded canvases

Each row carries the primitive rects and `port.js` calls the existing functions:
- fuel/o2: `drawMask(fuelMask | oxygenMask, colors, x, y)` then `drawGauge(gauge.x, gauge.y, hud.fuel, tankFuel, color, gauge.cells)` then `drawText(amount)` and `drawText(level)`.
- slots: `drawText("Q")` then `layout.slotW/H/Gap`-style cells in `frame.hud.maxActions` count, filled when queued? No — on the station the queue is empty; the cells show the *limit* (4/5/6) as empty framed cells with a filled style only for the cells the current level unlocked (base 4 in border colour, upgraded cells in accent colour). Decision: draw all `maxActions` cells; the first 4 in `hudColors.gaugeBorder`, extra cells in `hudColors.accent` so a purchase visibly adds cells.
- scanner: `drawScanIcon` centred in the row's 16 px sprite box.
- pill: `drawMask(scrapMask, scrapColors, ...)` cropped: the glyph occupies rows 2-12, cols 2-12 of its 16x16 mask, so the pill draws `drawMask` clipped to that 11x11 box at 1:1 with `drawText(price)` to its right; disabled pills use `buttonDisabledText` and a dimmed `globalAlpha`. Scrap uses its own dull-metal `scrapColors` palette, separate from the gold `oreColors` seam.

### Internal `parts` field stays

Renaming the JSON/Elm field `parts` would touch save encoding (`state-persistence`), decode defaults and ~40 tests. Only display strings and spec prose change to scrap; the field name remains. Risk accepted; no user-visible difference.

### Dropping `effect` and the stat strip

`upgradeEffect`, `UpgradeRowView.effect` and `stationRows`'s effect strings are removed from the station view: the gauge fill, gauge max and cells count already express the next level's effect. `UpgradeRowView` keeps `id, level, maxLevel, cost, enabled`. `ScreenView.lines` for the station becomes `[]`; the spec says the stat strip is gone. `turns` stays on `ScreenView` (used by the result screen and `ScreenView.turns` field).

### Fitting tiers keep the same shape

`StationMetrics` becomes per-tier: `pad, gap, rowGap, bh, minW, cells` (gauge cells), `showPillGlyph` (false drops the glyph, prints digits only in the pill), `showAmount` (false drops the current-amount digit), `fcols`, `colW`. Tiers descend from the current wide set to the narrow set; the narrowest phone tier (`cells = 6`, `showAmount = False`, `bh = 10`) fits 192 px with `sprite(16) + gauge(29) + level(17) + pill(~24) + gaps`. If `showPillGlyph = False`, the pill prints only the number on a scrap-coloured background so it cannot be confused with the level text.

## Risks / Trade-offs

- [Phone width: row content overflows 192 px with the amount digit and glyph pill] → The tier picker drops `showAmount` then `showPillGlyph` before reducing gauge cells; tests assert the box fits 320x160 and 390x700 viewports.
- [Whole-row hit targets could make `REFUEL` unreachable or swallow clicks when rows are small] → Only the four upgrade rows are whole-rect buttons; `REFUEL`/`UNDOCK` stay separate footer buttons with `minW` and a 2 px gap; tests assert no bought row overlaps the footer.
- [Dropping the effect text removes the only place `+4 FUEL` appears] → Gauge max and the level gauge growth show it; the effect stays in `ship-upgrades` data and is still testable via `tankFuel`/`tankOxygen`/`maxActions`/`scannerRadius`.
- [Slot cells styled by level could look like filled/queued actions] → Cells are empty framed boxes (never filled); upgraded cells use the accent border colour, matching the armed slot border in the HUD.
- [Spec scenario names that still say "parts" in `ship-upgrades`] → Keep scenario names unchanged (archive guard rejects renamed scenarios in MODIFIED blocks); update descriptions and THEN lines to scrap.

## Migration Plan

Single code change, no save migration: layout and drawing are presentation only; `ScreenAction` ids and the model fields (`parts`, `upgrades`) are untouched, so saved runs on the station screen reload into the new panel. Rollback is reverting the change commit.
