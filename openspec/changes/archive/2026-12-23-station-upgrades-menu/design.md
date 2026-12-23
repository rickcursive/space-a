# Design

## Context

See `proposal.md` - Why. Current state in `src/Main.elm` and `src/port.js`:

- Run state on `Model` (`src/Main.elm:812`) has `fuel`, `oxygen`, `parts`, `turn`,
  `collected`, `screen`, etc. `startRun` (`:1567`) resets run fields for a new
  seed.
- Tuning constants: `startFuel = 42`, `startOxygen = 8`, `maxActions = 4`,
  `refuelCost = 3`, `fuelPickupAmount = 8`, `oxygenPickupAmount = 2`, `+1 part`
  per pickup in `moveWithEvents` (`:1670`, `:1675`).
- `maxActions` is read as a constant at ~13 call sites in `src/Main.elm`
  (`addAction`, queue limit checks, `reachableCells` budget, ability-slot
  reservation, tutorial route/checks, HUD payload, `scheduledAt` world-gen);
  `tests/GameTest.elm` references it ~30 times. `port.js` reads
  `frame.hud.maxActions` for slot layout.
- HUD payload already carries `maxFuel = startFuel` and
  `maxOxygen = startOxygen` (`src/Main.elm:3398-3400`); `drawGauge` (`port.js:660`)
  scales by that max.
- Docking oxygen refill caps at `max oxygen startOxygen`
  (`:1819` and `:2254`). `canRefuel`/`refuel` (`:2661-2672`) compare against
  `startFuel` and spend `refuelCost`.
- `ScreenView { kind, title, lines, turns, buttons }` (`:90`) is one flat box;
  `screenLayout` (`port.js:865`) stacks lines then one column of buttons and
  does not check the logical height. Button clicks send `screenBtn.label`
  (`port.js:1253`) and `updateScreen` matches label strings (`:2680`).

## Goals / Non-Goals

**Goals:**
- A single, obvious place for upgrade rules (track definitions, max levels,
  effect per level, next price) reused by logic, payload and tests.
- Upgraded maxima flow into HUD gauges, queue slots, reachability and refuel
  without new rendering code.
- Station panel fits the logical buffer down to small windows, with layout
  computed once and used for both drawing and hit-testing.

**Non-Goals:**
- Persistent upgrades across runs, save data, new tile kinds, new station
  actions, or scrolling/paging UI.
- Changing salvage pickup amounts, refuel price, oxygen free refill or the
  corridor salvage guarantee schedule (world-gen stays on the base limit 4).
- Reworking the title/help/result screens beyond button ids.

## Decisions

- **`Upgrades` record on `Model`.** `type alias Upgrades = { fuelTank : Int,
  oxygenTank : Int, actionSlots : Int }`, initial values 0 in `init` and reset
  in `startRun`. Track definitions live next to the other constants:

  | track        | max | effect/level | base max |
  |--------------|-----|--------------|----------|
  | `FuelTank`   | 5   | +4 fuel      | 42       |
  | `OxygenTank` | 5   | +2 oxygen    | 8        |
  | `ActionSlots`| 2   | +1 action    | 4        |

  Derived helpers: `tankFuel`, `tankOxygen`, `actionLimit` (base + level).
  Alternative: a `Dict String Int`. Rejected: three fixed tracks with typed
  access are simpler and make exhaustive case matches possible.

- **Doubling price.** `upgradeCost level = 3 * 2^level`, capped/irrelevant at
  max level. Buying is `buyUpgrade track model`: allowed only on
  `ScreenStation`, below max level, and `parts >= cost`; deducts cost, raises
  level, leaves fuel/oxygen/turn/ship untouched (cap-only effect). Alternative:
  per-level price table. Rejected: doubling formula is one line and matches the
  agreed rule.

- **Action limit becomes derived.** Replace constant reads of `maxActions` in
  rule code with `actionLimit model`, and keep `maxActions` as the base
  constant (`maxActions = 4`) used by world-gen (`scheduledAt`) and as the
  default in tests that assume no upgrades. `HudView.maxActions` is set from
  `actionLimit model` already, so `port.js` slot layout needs no change beyond
  existing payload use. Tests referencing `maxActions` continue to mean the
  base limit; new tests use `actionLimit`.

- **Refuel and oxygen cap use upgraded maxima.** `canRefuel` compares
  `model.fuel < tankFuel model`; `refuel` sets `fuel = tankFuel model`; docking
  refill uses `max model.oxygen (tankOxygen model)`. `startRun` sets fuel/oxygen
  to the base maxima (upgrades are reset first).

- **Screen buttons use ids.** Extend `ButtonView` with `id : String` (or add
  `ScreenButton { id, label, enabled }`); `screenLayout` copies `id` onto the
  hit box and `port.js` sends `screenBtn.id`, while `updateScreen` matches ids.
  Existing labels map to ids (`start`, `how-to-play`, `back`, `title`,
  `play-again`, `refuel`, `undock`, `end-run`). Upgrade buttons use
  `upgrade:fuel-tank` etc. Alternative: keep label matching and make labels
  unique. Rejected: price-bearing labels (`BUY 6`) would change the id on every
  purchase and couple dispatch to formatting.

- **Station screen payload.** Keep `ScreenView` and add `rows : List
  UpgradeRowView` (`id`, `label`, `level`, `maxLevel`, `effect`, `cost`,
  `enabled`), `layout : Maybe StationLayout` for the station screen, and the
  footer buttons in `buttons`. `drawView` builds the rows from the upgrade
  definitions; the station `layout` holds the already-placed title, compact
  stat strip (`TURNS`, `PARTS`, `FUEL cur/max`, `O2 cur/max`), per-row label /
  `level/max` / `+effect` text positions, separator lines, and all button rects
  (upgrade buy buttons priced `BUY <cost>` or `MAX`, footer `REFUEL`, `UNDOCK`,
  `END RUN` in one row when space allows). `port.js` draws those rects as-is
  and hit-tests the same list. Alternative: generic `items` list. Rejected:
  only the station screen needs rows; a dedicated payload keeps
  title/help/result untouched. Alternative: compute the layout in `port.js`.
  Rejected after implementation: putting it in Elm makes tie-breaks and fit
  tests possible in `tests/GameTest.elm`.

- **Fit-to-screen layout in Elm (`stationLayout`).** Compute the preferred
  metrics from `tall = hudHeight >= 64` as today, then try tiers in order:
  reduce padding/gaps and button height, collapse the row's effect text, wrap
  the footer onto two rows, and finally clamp button height so the box fits.
  The same layout object drives drawing and hit-testing, so a fitted button's
  rect is always its hit area. No scrolling state exists. Alternative: one
  fixed tiny layout for all sizes. Rejected: wastes space on desktop and hurts
  readability.

- **Effect text.** Tank rows show `+4 FUEL` / `+2 O2` (next level), action rows
  show `+1 ACTION`; at max level show `MAX`. Add a `/` glyph to the `port.js`
  font table so rows can render `level/max` compactly. Rows are laid out as a
  table: shared columns for label, level, effect and right-aligned buy buttons,
  with footer buttons separated by the gap.

## Risks / Trade-offs

- [`maxActions` call sites missed] -> Search all reads after the change; tests
  for `actionLimit` 4/5/6 cover queue limit, reachability, ability reservation,
  tutorial submit and HUD payload.
- [Tutorial assumes constant 4] -> Tutorial route/checks switch to
  `actionLimit model`; tests start with no upgrades (limit 4), so existing
  tutorial tests stay valid; add a test that the tutorial submit step uses the
  upgraded limit.
- [Font lacks `/`] -> Add the `/` glyph to `port.js` font map, or render
  `LEVEL 2-5`; tests check the row strings in the Elm payload, not pixels.
- [Short window fitting squeezes tap targets] -> Keep a minimum button height;
  if even the floor cannot fit, drop the stat strip to two compact lines before
  shrinking further. Manual check at narrow/short windows remains the visual
  gate.
- [Docking refill cap update missed in one of two paths] -> Both `finishPhase`
  and `startTick` docking paths use `tankOxygen`; tests cover docking after
  buying an oxygen upgrade.
- [Upgrade labels change with price] -> Dispatch by id, never label; test
  clicking a priced buy button after a purchase.

## Migration Plan

1. `Model.upgrades`, constants, `tankFuel`/`tankOxygen`/`actionLimit`,
   `upgradeCost`, `canBuyUpgrade`, `buyUpgrade`; reset in `startRun`.
2. Replace rule reads of `maxActions`, `startFuel`/`startOxygen` maxima in
   docking/refuel/HUD payload with derived values.
3. Screen button ids in `Main.elm`/`port.js`; station payload with rows; fit
   layout in `screenLayout`/`drawScreen`; add `/` glyph if needed.
4. Tests in `tests/GameTest.elm`; `devenv test`; `devenv shell --no-tui -- build`.
5. Sync specs on archive.

Rollback: single commit; no persisted data.
