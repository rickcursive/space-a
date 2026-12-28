# Design

## Context

See proposal.md - Why. Relevant current code in `src/Main.elm` (after `ice-block-yields` landed):

- `initialCycles seed c tile` (`src/Main.elm:674`): ice and mineable debris both `2 + modBy 4 h` (`h = hash seed c.x (c.y + 101)`), with the ring ice scripted to 3 and the ring debris to 2.
- `yieldFor : Seed -> Coord -> Int -> Tile -> MinedYield` (`src/Main.elm:3602`) returns a record `{ part, oxygen, fuel }`. For `MineableDebris` it returns `part = 1` when `modBy 2 roll == 0` or when `c == ringMineableCell`, otherwise 0.
- `laserWithEvents` (`src/Main.elm:3558`) applies the record outcome to `model` (`parts + outcome.part`, `oxygen + outcome.oxygen`, `fuel + outcome.fuel`), logs each positive amount via `logYield`, and emits `Mined target outcome`.
- The cue (`CueView.gains : List GainView`, `outcomeGains`) and the pickup log (`logPickup yield amount ...`) already carry per-resource amounts; `src/port.js` `logText` and the laser cue render from those amounts.

## Goals / Non-Goals

**Goals:**
- Mineable debris reliably pays 1 scrap on its first two hits, rolls 50% on later hits, and grants +1 scrap on the exhausting hit.
- Mineable debris durability 2-5; the first two hits always exist.
- A debris hit can grant 2 scrap on one hit, and the feedback shows the actual amount.

**Non-Goals:**
- Changing ice yields or cycles (owned by `ice-block-yields`; ice stays 2-5 cycles, always yields).
- Changing the station economy (refuel price, upgrade prices) or the corridor/salvage supply.
- Adding new feedback slots: a debris hit still yields at most one scrap cue and one log entry, whose amount can be 1 or 2.
- Save format or version changes: yields are recomputed from seed, coordinate and hit index.

## Decisions

### Mineable debris durability
`initialCycles` shares the ice hash and range for mineable debris: `2 + modBy 4 h` (2-5) where `h = hash seed c.x (c.y + 101)`; the static ring overrides stay (ring ice 3, ring debris 2, both within 2-5). The ring debris stays at 2 so the tutorial's two clicks still exhaust it.

### Mineable debris yield
In `yieldFor`'s `MineableDebris` branch:
- hit index 0 or 1 → 1 scrap (first two hits guaranteed).
- hit index >= 2 → 1 scrap when `modBy 2 (modBy 4 (hash seed (c.x * 31 + hit) (c.y * 17 + 7))) == 0`, else 0 (the existing roll and formula).
- when the hit exhausts the tile (`hitIndex + 1 >= initialCycles seed c tile`) → add 1 scrap to whatever the roll gave.

The exhaustion scrap is decided inside `yieldFor` from the hit index and `initialCycles`, so it stays a pure function of seed, coordinate and hit index and needs no extra state or parameter (the ring debris override of 2 cycles is already in `initialCycles`). The record outcome already carries the sum: `part = hitScrap + exhaustsPart exhausts`.

The ring debris override in `yieldFor` is removed: the general rule gives 1 scrap on hit 0 and 2 scrap on hit 1 (its second and exhausting cycle), which is what the tutorial expects (cue after the first hit, Submit opens after the second).

### Feedback amount
The cue and log builders use the outcome's part amount, so a `+2 SCR` cue and log entry render on an exhausting hit that also rolled a scrap. The debris part is one gain `{ resource = "part", amount = outcome.part }` and one log entry with that amount; `src/port.js` already formats from the amount, so no renderer change is needed.

### Tutorial
The tutorial ring debris at `(1,1)` keeps 2 cycles: hit 0 → 1 scrap, hit 1 → 2 scrap. `tutorialSalvageHits = 2` and the scrap cue after the first hit are unchanged; the tutorial scrap counter highlight after the first debris hit still shows 1 scrap gained. Tutorial tests assert per-hit scrap amounts (1 then 2).

## Risks / Trade-offs

[Scrap supply rises] → Debris now averages 1 + 1 + (cycles - 2) * 0.5 + 1 ≈ 2.75 scrap per tile over 2-5 hits (was 0.5-1.5 over 1-3), so scrap is roughly 2-3x more plentiful. That is the point (see proposal Why), but it makes refuel (3 scrap) and the first upgrade tiers cheap. If it overshoots, tune the later-hit roll or the exhaustion bonus rather than the structure.
[Ring debris yields 2 on its last hit] → The tutorial's second debris hit shows `+2 SCR`; that is intentional (roll 1 + exhaustion 1) and tests assert it.
[Existing tests assert the old debris rollout (50% every hit) and 1-3 cycles] → Updated `tests/GameTest.elm` mining and durability tests to the new debris rules.
