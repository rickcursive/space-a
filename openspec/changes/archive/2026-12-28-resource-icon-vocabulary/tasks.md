# Tasks

## 1. Mini icon set in port.js

- [x] 1.1 Add a ~9 px fuel mini mask + draw helper (or a clip of `fuelMask`)
      usable in the 9 px cockpit band and the log.
- [x] 1.2 Redraw oxygen as a compact ~9 px mini mask + draw helper (solid
      body, fewer strokes) that reads at both scales.
- [x] 1.3 Reuse `drawScrapMini` (or a shared mini draw helper) for the
      cockpit scrap counter so all three icons share one size and baseline.

## 2. Cockpit top row

- [x] 2.1 In `hudLayout`, measure the fuel, oxygen and scrap label slots as
      icon width + gap instead of `textWidth("FUEL" | "O2" | "SCR")`; keep
      `TURN` as text.
- [x] 2.2 Draw the fuel, oxygen and scrap icons at the label origins and the
      numbers at the value origins; remove the `FUEL`, `O2` and `SCR` text
      draws.
- [x] 2.3 Update `cockpitHighlight` rects (oxygen, fuel, scrap cues) to start
      at the icon origin and cover icon + gauge + number.

## 3. Pickup log

- [x] 3.1 Replace `logText` with an amount-only text (`+<amount>`) and draw
      the resource mini icon before it in `drawPickupLog`.
- [x] 3.2 Size `logLayout` from icon width + gap + `textWidth("+8")` +
      padding so the panel never clips a two-digit amount.

## 4. How-to-play legend

- [x] 4.1 Add a legend to the help screen (flag/layout rect) drawing the
      fuel, oxygen and scrap icons each next to `FUEL`, `OXYGEN` and `SCRAP`
      in one row above the help lines.
- [x] 4.2 Size the help panel width/height to include the legend row in
      `screenLayout` (or the help layout data) so no line is clipped.

## 5. Tests and checks

- [x] 5.1 Add/adjust `tests/GameTest.elm` tests for the help panel legend
      and any cockpit label/layout assertions; run `devenv test`.
- [x] 5.2 Build with `devenv shell --no-tui -- build` and check the cockpit,
      log and help panel in the dev server at wide and narrow widths.

## Workflow follow-up

- Sync the delta specs into the main specs on archive (`canvas-hud`,
  `game-flow`, `mining`, `station-hub`).
