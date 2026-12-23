# Design

## Context

See `proposal.md` - Why. Relevant current state in `src/Main.elm` and `src/port.js`:

- `tick` reduces both `fuel` and `oxygen` by 1 (`max 0`); `evaluate` returns `Lost` when either is 0 away from the station; `submit` and `startTick`/`finishPhase` call them once per turn.
- `moveWithEvents` resolves a move: blocked by debris -> bump; `Salvage Fuel`/`Salvage Oxygen` -> adds `salvageAmount` (2) to that resource, +1 part, records `collected`; otherwise plain move. No fuel cost exists today.
- `startFuel = 8`, `startOxygen = 8`, `salvageAmount = 2`, `refuelCost = 3`, `maxActions = 4`.
- `scheduledAt length p` places corridor salvage using both clocks as 1 per tick: fuel at the first move of turns `startFuel, startFuel+salvageAmount, ...` (positions `p = 4*(t-1)+1`), oxygen at the second move of turns `startOxygen, startOxygen+salvageAmount, ...` (positions `p = 4*(t-1)+2`).
- `drawView` builds a cue record `{ kind, resource, progress, x, y }` per phase; `port.js` `drawSalvageCue` hardcodes `"+2"`, `drawGauge` clamps one cell per unit with `cells` = 6 or 10, and `hudLayout` lays out the gauges using only `frame.hud.fuel`/`frame.hud.oxygen`.
- `Model` holds the run state; `HudView`/`Frame` payloads are plain records shared with `port.js`.

## Goals / Non-Goals

**Goals:**
- Make the two resources different clocks: fuel per move, oxygen per turn.
- New tuning constants (fuel 42, oxygen 8, fuel pickup +8, oxygen pickup +2) isolated so they are easy to change.
- Keep corridor crossing guarantee true under the new clocks.
- HUD reads correctly with non-trivial tank sizes (42 units in 10 gauge cells) and shows the real pickup amount.

**Non-Goals:**
- Station upgrades, endless progression economy, salvage density scaling.
- Fuel costs for Scan or blocked moves.
- Changing turn structure, action limit, queue, docking/refuel rules, or the execution phase model beyond the new stall cue.

## Decisions

- **Fuel cost on move in `moveWithEvents`.** On a successful move (including a move onto a salvage tile), fuel decreases by 1, clamped at 0. Blocked moves (bump) and `Scan` do not cost fuel. The pickup amount is then added on top (`fuel = max 0 (fuel - 1) + 8`), so the net gain of a fuel pickup is +7 fuel. The tick only reduces oxygen.
  - Alternative: charge fuel at the start of the action before checking the tile. Rejected: same result for successful moves, but it would also charge blocked moves unless the check is duplicated.

- **Stall at zero fuel.** Before resolving a passable move, if `fuel <= 0`, the action resolves as a stall: the ship stays on its tile (heading updated like a bump), no fuel is spent, no tile is revealed, and a `Stalled target` event is emitted. New `StallPhase target` mirrors `BumpPhase`: `shipTileFloat` nudges the ship toward the target and back, and `drawView` emits a `"stall"` cue so `port.js` draws a rising `NO FUEL` label at the ship (no debris flash). The run is not lost on the stall itself; `evaluate` at the tick loses it when the ship is away from the station and a resource is 0, as today.
  - Alternative: lose immediately when a move would hit 0. Rejected: it removes the last-move tension and contradicts the docking-safe rule; losing at the tick keeps a single loss point.
  - Note: because a 0-fuel ship dies at the tick unless it is on the station, a stall can never become a recoverable soft-lock.

- **Per-resource pickup amounts.** Replace the single `salvageAmount` with `fuelPickupAmount = 8` and `oxygenPickupAmount = 2`; `pickupAmount resource` returns the right constant. Parts per pickup stay +1. `startFuel = 42`, `startOxygen = 8`. All constants stay top-level in `src/Main.elm` next to the current ones.

- **Corridor salvage schedule re-derived.**
  - Fuel (1 per move): a pickup must land at or before the move count where fuel would hit 0. Fuel after `n` moves with `k` fuel pickups is `startFuel - n + k*fuelPickupAmount`. Place fuel salvage at `p = startFuel + i*fuelPickupAmount` for `i >= 0` (42, 50, 58, ...), provided `p < length` (never on the station). Before each filler move fuel is > 0.
  - Oxygen (1 per turn): unchanged timing because the oxygen clock is still 1 per turn: oxygen salvage at positions `p = maxActions*(t-1) + 2` for `t = startOxygen + i*oxygenPickupAmount` (turn 8, 10, 12, ... -> p = 30, 38, 46, ...). The `+2` offset keeps it off the fuel positions (fuel `p ≡ startFuel (mod 8)`, oxygen `p ≡ 6 (mod 8)`; for the default constants they never collide, and fuel still wins if they ever do).
  - The `maxActions < 2` fallback branch is updated the same way (fuel spaced by `fuelPickupAmount` from `startFuel`, oxygen spaced by `oxygenPickupAmount` from `startOxygen - 1`).
  - For the default 16-tile corridor with 42 fuel, no scheduled salvage is needed (crossing costs 16 fuel and 4 turns), so seeded pickup placement near the start ring is unaffected.
  - Alternative: place pickups every `k` moves (position-based, ignoring turn alignment). Rejected: oxygen must be placed inside a turn boundary to be collected before that turn's tick; keeping the existing turn-aligned positions avoids an extra ordering analysis.

- **Gauge fill proportional to tank.** Add `maxFuel` and `maxOxygen` (the starting amounts) to the HUD payload. `drawGauge(x, y, value, maxValue, fillColor, cells)` fills `value <= 0 ? 0 : max(1, ceil(cells * value / maxValue))` cells, so 42/42 fills all 10 cells, 21/42 fills 5, and a low value still shows at least one cell. Numeric values remain printed beside the gauge.
  - Alternative: add more cells. Rejected: 42 cells do not fit the HUD width; proportional fill is honest and keeps the retro bar.

- **Pickup cue amount.** Extend the draw cue payload with `amount : Int` (string `text` is not needed; the port formats it). `drawView` sets it from `pickupAmount resource` for `SalvagePhase` (or from the `Salvaged` event amount, which is the same constant). `port.js` draws `"+" + cue.amount` instead of the hardcoded `"+2"`.
  - Alternative: send the formatted text from Elm. Rejected: Elm sends the number like every other HUD value; the pixel font already formats digits.

- **Tick flash only oxygen.** `fuelFlash` is true only for `FuelFlash`; `oxygenFlash` stays true for `OxygenFlash` and `TickFlash`, since the tick no longer changes fuel.

- **Help panel copy.** Update `HOW TO PLAY` lines in `drawView` to state oxygen drains each turn and fuel each move, and update the startup dialogue if the framing mentions fuel/oxygen pace (currently it does not).

## Risks / Trade-offs

- [Corridor guarantee tests hardcode the old schedule and pace] -> Rewrite the `scheduledAt` positions and the full-pace crossing simulator to use the per-move fuel cost and new constants; assert the crossing still reaches the station for a range of lengths and seeds.
- [A queued sequence can end with fuel 0 mid-turn: the ship can stall on a later queued move before the tick] -> Stall is a side-effect-free no-op (no fuel, no move, target not revealed); the tick then loses the run as specified.
- [Fuel 0 next to a fuel canister is unrecoverable] -> Accepted: fuel 0 away from the station already loses at the tick; the stall only prevents phantom moves with an empty tank.
- [Gauge rounding hides tiny amounts] -> `max(1, ceil(...))` keeps at least one cell for any positive value; tests cover full, half, zero.
- [Stall text `NO FUEL` width on narrow layout] -> Draw it centered above the ship in the world area where the tile is at least 7 font cells wide; clamp to the world area horizontally if needed. Verify in existing narrow-layout tests only that the payload carries the cue; visual check stays manual.
- [Existing tests assert `salvageAmount` in many places] -> Replace with `fuelPickupAmount`/`oxygenPickupAmount` per resource; update tick/submit/docking expectations for fuel-per-move.

## Migration Plan

1. Constants and helpers (`startFuel`, `startOxygen`, `fuelPickupAmount`, `oxygenPickupAmount`, `pickupAmount`).
2. Rule changes in `tick`, `moveWithEvents`, new `Stalled` event / `StallPhase`, `drawView` cues and HUD payload, `scheduledAt`.
3. `src/port.js`: pickup amount text, proportional gauge, stall cue, tick flash.
4. Update `tests/GameTest.elm` and run `devenv test`; build with `devenv shell --no-tui -- build`.
5. Help panel copy and spec sync.

Rollback: revert the single commit; no persisted data or schema is touched.

## Open Questions

None - the tuning values and the stall/loss rule were decided during exploration.
