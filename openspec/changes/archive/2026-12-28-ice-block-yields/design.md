# Design

## Context

See proposal.md - Why. Relevant current code in `src/Main.elm`:

- `initialCycles seed c` (`src/Main.elm:655`): `1 + modBy 3 (hash seed c.x (c.y + 101))` for every mineable tile, with the ring ice scripted to 3 and the ring debris to 2.
- `yieldFor : Seed -> Coord -> Int -> Tile -> Yield` (`src/Main.elm:3559`) returns one enum outcome per hit (`YieldPart`, `YieldOxygen`, `YieldFuel`, `YieldNothing`). `laserWithEvents` (`src/Main.elm:3516`) applies that single outcome to `model`, appends one `PickupLogEntry` via `logPickup`, and emits `Mined target outcome`.
- `Mined outcome` becomes `LaserPhase target outcome`; the cue view has one `resource`/`amount` pair (`src/Main.elm:6370`), `flashKind` maps a `LaserPhase` outcome to a single flash, and `src/port.js` `drawCue` ("laser") draws one floating `+amount`.
- The pickup log (`PickupLogEntry { resource, amount, age, target }`) and its flight view already work as a flat list of single-resource entries.

## Goals / Non-Goals

**Goals:**
- Ice always yields and can yield both oxygen and fuel from one hit, with amounts that are deterministic per seed, coordinate and hit index.
- Ice durability 2-5; the first two ice hits are fixed (+1 oxygen, +4 fuel each); later hits roll fuel 1-4 and oxygen 0-1.
- Feedback (cue floats, log entries, flights) shows each yielded resource with its own amount.

**Non-Goals:**
- Changing mineable debris yields or cycles (stays 1-3 cycles, 50% 1 scrap).
- Save format or save version changes: the hit-count dict (`mined`) already stores everything needed; yields are recomputed from seed, coordinate and hit index.
- Changing tutorial steps/cues (the ring ice still takes 3 cycles so the scripted `tutorialIceHits = 3` still completes the tile).

## Decisions

### Ice durability
`initialCycles` keeps the existing hash and gains a tile-kind branch: mineable debris `1 + modBy 3 h`, ice `2 + modBy 4 h` (2-5). The static ring overrides stay (ring ice 3, ring debris 2); the ring ice's 3 is within 2-5.

### Outcome carries amounts for every resource
Replace the single-enum yield with a record outcome, e.g. `type alias MinedYield = { part : Int, oxygen : Int, fuel : Int }`. `yieldFor` returns it:
- Non-mineable / nothing: all zeros.
- Mineable debris: 50% `part = 1` as today.
- Ice: hit index 0 or 1 → `{ oxygen = 1, fuel = 4 }`; hit index >= 2 → `{ fuel = 1 + modBy 4 (hash seed (c.x * 31 + hit) (c.y * 17 + 7)), oxygen = modBy 2 (hash seed (c.x * 17 + hit) (c.y * 31 + 13)) }`. The fuel roll reuses the existing formula; oxygen uses a different salt pair so it is independent of the fuel roll. When the hit is the tile's last cycle (`hitIndex + 1 >= initialCycles seed c`), the outcome also has `part = 1`.

The exhaustion scrap is decided inside `yieldFor` from the hit index and `initialCycles`, so it stays a pure function of seed, coordinate and hit index and needs no extra state or parameter (the ring ice's 3-cycle override is already in `initialCycles`).

Alternative: keep `Yield` as the enum and emit two `Mined` events for a two-resource hit. Rejected: two events would add two execution phases and two cues for one laser action and complicate the "one laser = one phase" timing.

`Yield` (the enum) remains as the log/cue resource label. The record outcome replaces it in `Mined`, `LaserPhase` and `stepWithEvents`.

### Applying a multi-resource outcome
`laserWithEvents` applies each positive amount: `parts + outcome.part`, `oxygen + outcome.oxygen`, `fuel + outcome.fuel`; each positive amount appends its own `PickupLogEntry` to `model.log` (so one hit can add a fuel entry and an oxygen entry; oxygen with amount 0 adds none). The log cap `logCap = 5` applies to the combined list as today.

### Cue and flash for two resources
`CueView` keeps `resource`/`amount` (used by the ping cue and as a port fallback) and adds `gains : List GainView` (`{ resource, amount }`), built from the positive parts of the outcome; `src/port.js` `drawCue` loops over `gains`, drawing each resource's gain in its colour side by side with its own amount. `hudFuelFlash`/`hudOxygenFlash` are set from the outcome amounts (fuel > 0, oxygen > 0) instead of a single `flashKind`, with the tick phase still flashing the oxygen gauge.

### Tutorial ring ice
The ring ice still uses the general ice rule: hits 0 and 1 give +1 oxygen and +4 fuel; hit 2 is the random roll (1-4 fuel, 0-1 oxygen) from the seed. The tutorial's O2 and fuel cues fire after the first ice laser as before (they are driven by the queue and `tutorialIceHits`, not by the yield values).

## Risks / Trade-offs

[Ice supply rises] → Ice now yields on every hit and both resources; later hits are smaller (1-4 fuel, 0-1 oxygen) and ice is only 5% of tiles with 2-5 cycles, but total supply per ice tile is 8-20 fuel and 2-5 oxygen. Rebalancing is a tuning change of the roll ranges, not structure.
[Log cap with two entries per hit] → A two-resource ice hit takes 2 of the 5 log slots; acceptable, both fade after 4 s.
[Existing tests assert the old enum outcome and tutorial script] → Update `tests/GameTest.elm` mining, cue and pickup-log tests to the record outcome and the new fixed/varied ice amounts.
