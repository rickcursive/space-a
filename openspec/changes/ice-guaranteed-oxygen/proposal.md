# Proposal

## Why

Ice blocks are the only source of oxygen, yet a later ice hit only grants oxygen on a coin flip (0-1), so mining ice can still leave the tank short while the player is counting on it. Making every ice hit grant exactly 1 oxygen turns ice into a reliable oxygen source and matches the "always yields both resources" promise of the ice rule.

## What Changes

- **Ice later-hit oxygen** is fixed at 1: the 3rd and later hits on an ice tile grant 1 oxygen (was 0-1, a deterministic 50/50 roll). Fuel on later hits stays 1-4.
- **Ice oxygen roll removed**: the `oxygenRoll` hash roll in `yieldFor` is dropped; every ice hit yields 1 oxygen (still capped at the remaining tank room).
- **No zero-oxygen ice hit**: the pickup log and cue never see an oxygen amount of 0 from an ice roll, so the "zero oxygen roll is not logged" case disappears (a hit at a full oxygen tank still logs nothing for oxygen).
- **Tutorial ring ice**: unchanged in behaviour; its hits each give 1 oxygen and 4 fuel, and its 3rd (exhausting) hit now also gives 1 oxygen (was 0-1).

## Capabilities

### New Capabilities
(none)

### Modified Capabilities
- `mining`: the ice yield rule in "Laser yields from mineable tiles" — later hits grant 1 oxygen instead of 0-1, and the ice scenarios updated accordingly.
- `canvas-hud`: the pickup log scenario "A zero oxygen roll is not logged" is reworded to the full-tank case (oxygen at maximum), since ice no longer rolls zero oxygen.

## Impact

- `src/Main.elm`: `yieldFor` ice branch (later hits use `oxygenPickupAmount` for oxygen; drop `oxygenRoll`).
- `tests/GameTest.elm`: later ice-hit yield range tests, the zero-oxygen log test, and determinism assertions.
- OpenSpec specs listed above.
