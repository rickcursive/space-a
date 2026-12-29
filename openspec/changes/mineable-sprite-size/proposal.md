# Proposal

## Why

Mineable tiles currently draw the same intact, full-size sprite before their first hit, whatever their durability (2-5 cycles): an untouched 2-cycle tile and an untouched 5-cycle tile look identical until the player has spent at least one turn mining them. That hides the seed-rolled remaining hits the player is about to spend turns on. The previous change deliberately chose this ("keep the rolled durability hidden until mining starts"), and the user now wants it reversed: always show the sprite that matches the tile's actual remaining cycles, including on untouched tiles.

## What Changes

- **Sprite size always matches the real remaining hits**: every mineable tile is drawn with the sprite for its actual remaining cycle count immediately, not only after a hit. An untouched 2-cycle tile draws the 2-hit sprite; an untouched 5-cycle tile draws the full intact sprite.
- **No more "one intact sprite for every unhit tile" rule**: the requirement that unhit tiles draw the same full-size intact sprite regardless of initial cycle count is removed. The tile-string encoding changes accordingly: the second digit of a mineable tile is always its remaining cycle count (`1`-`5` for live tiles; `0` is gone for mineable tiles), so a 5-cycle tile is distinguishable from a 2-cycle tile from the moment it is revealed.
- **Five live states per kind**: intact (5 remaining), and the four damaged states (4, 3, 2, 1 remaining) — but now keyed by remaining cycles whether or not the tile has been hit. The intact sprite is only used for a 5-cycle tile; a 4-cycle tile that has never been hit draws the `4` damaged sprite.
- **Same for both kinds**: mineable debris and ice keep their distinct visual language (gold seam / cyan crystals) in every state.
- Minimap and full map keep their flat per-kind colour.

## Capabilities

### New Capabilities

(empty)

### Modified Capabilities

- `canvas-hud`: "Mineable tile rendering" is replaced by "Mineable tile rendering by remaining hits" (no more "one intact sprite shared by every unhit tile"; the sprite is keyed only by remaining hits). The "Station tiles encode their sprite quadrant" requirement's non-station clause now names the remaining cycle count instead of the damage state.
- `mining`: "Mineable tiles encode their damage state" is replaced by "Mineable tiles encode their remaining hit count": a mineable tile's second tile-string character is its remaining cycle count (`1`-`5`) at all times, not `0` for never-hit tiles.

## Impact

- `src/Main.elm`: `cellCode` second-digit encoding for mineable tiles — drop the `hitsOn == 0 -> "0"` branch and always send `remainingCycles`.
- `src/port.js`: `drawMineableDebris` / `drawIce` sprite state lookup now accepts `5` as the intact sprite and maps `1`-`4` to the damaged masks using remaining cycles without a separate "unhit" branch; the damage digit is whatever Elm sends.
- `tests/GameTest.elm`: encoding tests updated — untouched tiles encode their remaining cycle count (`2`-`5`), and the dedicated "untouched ... encode 0" test is replaced.
- No change to cycle rules, yields, save format or the `mined` hit map.
