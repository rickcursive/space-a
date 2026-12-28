# Design

## Context

`src/Main.elm` owns the upgrade state (`Upgrades` record on `Model`) and the
purchase rule: `canBuyUpgrade` checks the station screen, max level and parts,
and `buyUpgrade` raises the track level and deducts the price. Tank capacity is
derived: `tankFuel model = startFuel + fuelTankGain * model.upgrades.fuelTank`
and `tankOxygen model = startOxygen + oxygenTankGain * model.upgrades.oxygenTank`.
Current fuel/oxygen live on `Model` and are otherwise untouched by `buyUpgrade`.
Tests in `tests/GameTest.elm` (`upgradeTests`) assert the current behaviour
including "fuel tank level raises maximum fuel by 4 without changing current
fuel" and "oxygen tank level raises maximum oxygen by 2 without changing current
oxygen" and "buying leaves fuel, oxygen, turn and position untouched".

## Goals / Non-Goals

**Goals:**
- Buying a fuel or oxygen tank level increases current fuel/oxygen by the same
  gain the level adds to the max, so the tank lands at the new maximum.
- Everything else about upgrades (prices, max levels, action slots, scanner,
  saved-run restore clamping, refuel) stays as it is.

**Non-Goals:**
- Changing the tank gains, max levels, prices or the station menu layout/copy.
- Changing docking oxygen refill or `REFUEL`.
- Changing what happens to a saved run with higher stored values (already clamped).

## Decisions

- **Fill at purchase time in `buyUpgrade`, not by deriving current from a
  different rule.** `buyUpgrade` already has the old model and the new level; add
  the gain to the current resource there:
  - `FuelTank`: `fuel = model.fuel + fuelTankGain` (the new level's +4).
  - `OxygenTank`: `oxygen = model.oxygen + oxygenTankGain` (the new level's +2).
  Because the previous invariant "current <= old max" holds, adding the level's
  gain keeps `current <= new max`; when the tank was full it lands exactly on
  the new max. Alternative rejected: recomputing current as
  `min newMax (current + gain)` — a redundant clamp given the invariant, and it
  hides a bug if the invariant ever breaks.
- **Only tank tracks change.** `ActionSlots` and `Scanner` leave fuel/oxygen
  untouched, matching the spec delta.
- **Tests**: update the two "raises ... without changing current" tests and the
  "buying leaves fuel, oxygen, turn and position untouched" test (which buys
  action slots, so it stays true; add a tank case), and add a case for a full
  tank staying full. Existing tests that buy a tank level and assert `fuel` is
  unchanged (e.g. `docked` fuel 20 -> 24, parts 197) must be updated to the
  filled values.

## Risks / Trade-offs

- [Existing tests/copy assume cap-only tank upgrades] → Update the affected
  assertions in `tests/GameTest.elm`; the station menu copy (`+4 FUEL`,
  `+2 O2`) already describes the capacity gain and stays accurate.
- [Refuel/`canRefuel` behaviour after a tank buy] → A tank bought at full
  leaves the tank full, so `REFUEL` stays disabled until fuel is spent; no
  code change needed.
