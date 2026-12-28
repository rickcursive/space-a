# Design

## Context

See proposal.md - Why. In `src/Main.elm`, `laserWithEvents` adds
`outcome.oxygen` / `outcome.fuel` to `model.oxygen` / `model.fuel` with no
upper bound. The same `outcome : MinedYield` flows into the `Mined target
outcome` event, which drives the floating gain (`cue.gains`), the pickup log
and the flying sprite, so the reported gain always equals the rolled gain.
Docking oxygen refill and `refuel` already target `tankOxygen` / `tankFuel`
and never overshoot.

## Goals / Non-Goals

**Goals:**
- Clamp fuel and oxygen to `tankFuel` / `tankOxygen` on every increase path.
- Keep the floating gain, pickup log and flying sprite consistent with the
  amount actually added.

**Non-Goals:**
- Changing tank sizes, upgrade costs or yield rolls.
- Capping `parts` (salvage is not a capped resource).

## Decisions

- **Cap at the source in `laserWithEvents`.** Compute the actual gains as
  `min outcome.fuel (max 0 (tankFuel model - model.fuel))` and the same for
  oxygen, then build an `applied : MinedYield` with `noYield`'s part field
  joined to those capped amounts, and pass `applied` to both the model
  update and the `Mined target applied` event. Alternative: clamp in the HUD
  view only — rejected, the model would still hold an over-cap value that
  persists into saves and affects `canRefuel` and gauges.
- **Clamp on restore.** In `restoreRun`, after setting `upgrades`, clamp
  the stored `fuel` / `oxygen` to the maxima computed from the saved
  upgrades, so a save written before this change (or hand-edited) cannot
  reintroduce an over-cap value. Alternative: clamp in save decoding —
  rejected, the decoder does not see the derived maxima cleanly and the
  model-level clamp covers every restore path.
- **Zeros are dropped naturally.** The cue/log code already skips resources
  whose amount is 0, so a hit at full tank floats and logs nothing without
  new filtering.

## Risks / Trade-offs

- [Tests asserting raw rolled yields] → existing mining tests that start at
  full tanks now see capped values; update them to start below cap or assert
  the capped result.
