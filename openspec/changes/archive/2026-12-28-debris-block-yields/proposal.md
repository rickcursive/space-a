# Proposal

## Why

Mining is now the only source of scrap, but a mineable debris block still whiffs on half its hits (50% chance to grant 1 scrap), is gone in 1-3 hits, and pays nothing when it is finally cleared. With no salvage drops and no corridor supply anymore, the expected scrap per tile is too low and too swingy to afford a refuel or the first upgrades, so getting hands on scrap is a chore. Giving mineable debris the same treatment as ice (guaranteed opening hits, a longer block, varied late hits, and a parting scrap when cleared) makes scrap income reliable early while keeping its total unpredictable.

## What Changes

- **Mineable debris durability** rises from 1-3 hit cycles to 2-5 (seed-deterministic, same hash); minimum is 2. Ice keeps its 2-5 cycles. (The static ring debris at `(1,1)` stays at 2 cycles.)
- **Mineable debris never whiffs on its first two hits**: the first two laser hits on a mineable debris tile each grant exactly 1 scrap.
- **Remaining debris hits** (3rd hit onward, for debris with 3-5 cycles): each hit has a 50% chance to grant 1 scrap and otherwise grants nothing, deterministic from seed, tile coordinate and hit index (same roll as today).
- **Exhausting a debris block** (the hit that brings its remaining cycles to zero) SHALL also grant +1 scrap, in addition to that hit's roll (so the last hit can grant 0+1 or 1+1 scrap).
- **Tutorial ring debris** at `(1,1)` follows the general rule: 2 cycles, first two hits each grant 1 scrap, so the second (exhausting) hit grants 1 (hit roll) + 1 (exhaustion) = 2 scrap; the existing tutorial scrap cue after the first hit still works.
- **Feedback amount**: a mineable debris hit still yields at most one floating scrap cue and one `+<amount> SCR` log entry per hit, with the amount carrying the hit's total scrap (for example `+2 SCR` on an exhausting hit that also rolled a scrap); the log and cue text use the actual amount rather than a fixed `+1`.

## Capabilities

### New Capabilities
(none)

### Modified Capabilities
- `mining`: mineable debris hit yields (first two hits always 1 scrap, later hits 50% 1 scrap, the exhausting hit also grants +1 scrap; tutorial ring debris follows the general rule), mineable debris hit-cycle range 2-5, and the ice yield requirement's debris clause and tutorial debris scenario updated to match.
- `canvas-hud`: the pickup log scrap entry and the mining cue show the hit's scrap amount (`+<amount> SCR`), including `+2` on an exhausting hit that also rolled a scrap.

## Impact

- `src/Main.elm`: `initialCycles` (mineable debris range 2-5; ice unchanged), `yieldFor` (debris first two hits fixed 1 scrap, later hits the existing 50% roll, plus 1 scrap on the exhausting hit; the ring debris override drops out or matches the general rule).
- `tests/GameTest.elm`: debris durability, debris yield, tutorial debris and pickup log tests.
- OpenSpec specs listed above.
