# Proposal

## Why

Mineable tiles currently draw the same intact sprite until only one hit remains: a fresh 5-cycle tile and a 5-cycle tile after its first hit look identical, and the only cue is a small crack at `cycles <= 1`. Players cannot read at a glance how much farming is roughly left on a debris or ice tile, so they fly on and mine blind, wasting turns on nearly-spent tiles or abandoning rich ones.

## What Changes

- **Initial size is unchanged**: every mineable tile, whatever its durability (2-5 cycles), is drawn as the same full-size intact sprite before its first hit, keeping the durability rolled by the seed hidden until mining starts.
- **Five sprite states per kind**: intact (never hit) plus four damaged states keyed by the remaining hit count after at least one hit: 1, 2, 3, 4 remaining hits. Each damaged sprite is hand-drawn (chipped rock / crystal shard fragments, cracks, rubble) rather than a scaled-down copy of the intact sprite, and is clearly smaller and more damaged the fewer hits remain (4 remaining is a lightly chipped shell, 1 remaining a small remnant). The first hit reveals the remaining count; everything before it remains uncertain.
- **Same treatment for both kinds**: mineable debris keeps its gold mineral seam on the remnants; ice keeps its cool cyan crystals in breaking clusters, so a damaged tile still reads as its kind and never as plain debris, empty space or the station.
- **Elm sends the visual state explicitly**: the tile string's second digit for mineable tiles changes from raw `remainingCycles` to `0` for an untouched tile and `1`-`4` for remaining hits after at least one hit (so an untouched 2-cycle tile is never confused with a damaged tile).
- The minimap / full map keep their flat per-kind colour (no per-state sprite there).

## Capabilities

### New Capabilities

(empty)

### Modified Capabilities

- `canvas-hud`: "Mineable tile rendering" now defines the intact-vs-hit visual contract and the 5 sprite states per kind (intact + 4 remaining-hit states); the "Station tiles encode their sprite quadrant" requirement's non-station clause is updated to account for mineable tiles carrying a damage state.
- `mining`: new requirement "Mineable tiles encode their damage state" (second tile-string character `0` for never-hit, `1`-`4` for remaining hits once hit).

## Impact

- `src/Main.elm`: `cellCode` second-digit encoding for mineable tiles (map hits/remaining cycles to the visual state digit `0`-`4`).
- `src/port.js`: `drawMineableDebris` / `drawIce` take the state digit; add four hand-drawn 16x16 damaged masks per kind; update `renderTileLayer` to pass the state digit.
- `tests/GameTest.elm`: tile-string encoding tests for mineable tiles (untouched `0`, after hits `1`-`4`, mined-out `1x`), and a check that untouched tiles of different durabilities encode the same digit.
- No spec change to cycle rules, yields, tank capacity, or save format; the `mined` hit map already records every hit, so existing saves keep working.
