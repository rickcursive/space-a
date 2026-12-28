# Design

## Context

See proposal.md - Why. Relevant current code in `src/Main.elm`:

- `yieldFor : Seed -> Coord -> Int -> Tile -> MinedYield` (`src/Main.elm:3709`) returns a record `{ part, oxygen, fuel }`. Its `Ice` branch gives `{ part = exhaustsPart exhausts, oxygen = oxygenPickupAmount, fuel = fuelPickupAmount }` on hits 0 and 1, and `{ part = exhaustsPart exhausts, oxygen = oxygenRoll, fuel = fuelRoll }` on later hits, where `oxygenRoll = modBy 2 (hash seed (c.x * 17 + hitIndex) (c.y * 31 + 13))` and `fuelRoll = 1 + modBy 4 (hash seed (c.x * 31 + hitIndex) (c.y * 17 + 7))`.
- `oxygenPickupAmount = 1` (`src/Main.elm:1884`) is the fixed oxygen amount already used on the first two ice hits.
- `laserWithEvents` caps the outcome at the remaining tank room and logs each positive amount; the cue and log builders already float/log only resources with an amount above zero, so no renderer change is needed.
- Tests: `tests/GameTest.elm` "later non-exhausting ice hits roll fuel 1-4 and oxygen 0-1 with no scrap" (line 8207) and "an ice hit with zero oxygen logs only the other resources" (line 8276, uses seed 42 ice at `(8,2)` whose third hit rolls no oxygen).

## Goals / Non-Goals

**Goals:**
- Every ice hit grants exactly 1 oxygen (capped by tank room), fixed on all hits.
- Later ice hits keep their deterministic 1-4 fuel roll.
- Yields stay a pure function of seed, coordinate and hit index.

**Non-Goals:**
- Changing ice cycles (2-5, ring ice 2) or the exhaustion scrap.
- Changing fuel amounts, debris yields, tank caps, or the save format.
- Any renderer change (`src/port.js` already renders from the amounts).

## Decisions

### Oxygen is a fixed amount, not a roll
In `yieldFor`'s `Ice` branch, use `oxygen = oxygenPickupAmount` (1) on every hit, not just hits 0-1; keep `fuel = fuelPickupAmount` on hits 0-1 and `fuel = fuelRoll` on later hits. Delete `oxygenRoll` entirely, since nothing else uses it.

Alternative considered: keeping a roll with a higher range (e.g. 1-2). Rejected: the request is a fixed 1, and a constant keeps the rule simple and matches the first-two-hits behaviour.

### Cap and logging unchanged
`laserWithEvents` already caps oxygen at the remaining room and logs/floats only amounts above zero, so a hit at a full oxygen tank still logs nothing for oxygen. No change to the log or cue builders.

### Tests to update
- Line 8207 test: assert later non-exhausting ice hits yield `o.oxygen == 1` (and fuel 1-4, part 0).
- Line 8276 test: with oxygen now always 1 on ice, the zero-oxygen log case cannot happen from an ice roll; replace it with a test that a later ice hit logs fuel, oxygen and the exhaust scrap (seed-42 ice at `(8,2)`, third hit). The "A zero oxygen roll is not logged" canvas-hud scenario is reworded to the full-tank case (oxygen at its maximum), which the existing tank-cap tests already cover.

## Risks / Trade-offs

[Oxygen supply rises] → Ice now gives 1 oxygen per hit over 2-5 cycles (was ~1.5-3.5 expected), so oxygen is roughly 1.5-2x more plentiful and ice becomes the reliable oxygen source. That is the intent; if it overshoots, tune the amount or cycles rather than reintroducing a zero roll.
[Existing zero-oxygen log test becomes invalid] → Update or replace it as described in Decisions; the tank-cap test still covers the "no oxygen logged at full tank" path.
