# Proposal

## Why

The station menu is hard to read and hides what things cost: it calls the currency `PARTS` while every other screen says scrap (`SCR`, `SCRAP`), upgrade buttons say only `BUY 3` and `Refuel` shows no price at all, and the four-row text table (`Fuel tank 0/5 +4 FUEL [BUY 3]`) drops the effect column on phones. The same information is already drawn elsewhere on screen as sprites and gauges (fuel, oxygen, queue slots, scan ring, scrap), so the station can reuse those views instead of a wall of text.

## What Changes

- Rebuild the station screen as reused HUD views instead of a text table, keeping all four upgrade tracks and their buy actions:
  - Fuel row: fuel sprite, fuel gauge, current amount, level `0/5`, price.
  - Oxygen row: oxygen sprite, oxygen gauge, current amount, level `0/5`, price.
  - Action slots row: the `Q` queue label and slot cells (the cells grow as slots are bought), level `0/2`, price.
  - Scanner row: the scan ring icon from the ability bar, level `0/4`, price; future ability upgrades (ping, mining laser) join as more rows.
- Name the currency **scrap** everywhere on the station screen (header wallet `scrap glyph + count` instead of `PARTS n`) and in the specs' prose (`salvage parts` / `parts` -> scrap). The scrap sprite/pill is always called scrap; a future `gold` resource is left free.
- Show the price on every buyable option, including `REFUEL` (`scrap 3`): a shared price pill with the scrap sprite and the number, `MAX` when a track is maxed, dimmed when unaffordable. The whole row is the tap target.
- Drop the stat strip (`TURNS`, `PARTS`, `FUEL x/y`, `O2 x/y`): fuel and oxygen live in their rows, scrap is the header wallet, and the turn counter is no longer shown on the station screen.
- Keep the panel fitting every window size without scrolling, now fit to the new rows.

## Capabilities

### New Capabilities
- none

### Modified Capabilities
- `station-hub`: station screen content (rows, header wallet, no stat strip), scrap naming, `REFUEL` shows its 3-scrap price, upgrade rows requirement replaced by the reused-view layout.
- `canvas-hud`: station panel drawing (reused sprites/gauges instead of text rows/stat strip), fitting requirement wording, pointer hit targets (whole row).
- `ship-upgrades`: currency name in the capability text (`salvage parts` -> scrap) only; prices, levels and effects unchanged.

## Impact

`src/Main.elm` (station screen view, `StationLayout`, `stationRows`, `stationLayout`, `buyLabel`), `src/port.js` (station panel drawing, new drawn elements: gauges, sprites, price pills, queue cells; hit-testing), `tests/GameTest.elm` (station layout and screen view tests). No save format, game rule, price, max level or action id changes.
