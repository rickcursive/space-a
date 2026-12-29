# Design

## Context

See `proposal.md` - Why. Two pieces of code already carry the state:

- `src/Main.elm` (`cellCode`, ~line 6682): for a mineable tile, sends `"0"` when `hitsOn model.mined c == 0`, otherwise `String.fromInt (remainingCycles model.seed model.mined c tile)`.
- `src/port.js` (`drawMineableDebris`, `drawIce`): `state` `0` or `5` draws the intact mask, `1`-`4` draws the hand-drawn damaged mask for that many remaining hits. `5` already works as "intact" because the function only takes the damaged branch for `1`-`4`.

Remaining cycles are already deterministic from the seed and hit count (`remainingCycles seed hits c tile = initialCycles - hitsOn`), so no new data is needed.

## Goals / Non-Goals

**Goals:**
- The sprite state sent to the canvas is the tile's real remaining hit count at reveal time, hit or not.
- One encoding rule for mineable tiles: second digit = remaining cycles (`1`-`5`).

**Non-Goals:**
- No change to cycle counts, yields, mining rules, save format, or the `mined` hit map.
- No new sprites: the existing five states per kind are reused; "intact" is now simply the `5`-remaining state.

## Decisions

- **Drop the `hitsOn == 0 -> "0"` branch in `cellCode`.** Mineable tiles always encode `remainingCycles`. Keeps the single `remainingCycles` source of truth; avoids a parallel "unhit" flag in the tile string.
- **Keep `0` as "intact" in `port.js` for safety, but treat `5` as intact too.** The drawing code already treats anything outside `1`-`4` as intact, so no logic change is required there beyond updating the comment; a `5` digit draws the intact mask and `1`-`4` draw the matching damaged mask. Keeping the fallback avoids touching the renderer for a value Elm no longer sends.
- **No `purpose`/save change.** `mined` already records hits per tile; `initialCycles` is seed-derived, so restoring a save with unhit low-durability tiles draws them correctly.
- **Delta uses REMOVED + ADDED for the two reworded requirements** (and MODIFIED for the station-quadrant requirement). OpenSpec's MODIFIED rejects dropping a scenario the main spec still has, and the old "Untouched tiles look identical regardless of durability" and "Untouched mineable tiles encode `0`" scenarios are deliberately removed; the previous `scanner-level-zero` and `tutorial-rescript` changes used the same REMOVED + ADDED pattern for superseded requirements.

## Risks / Trade-offs

- [Revealed durability gives information earlier] → Intended by the user; it removes the "hidden until first hit" property the previous change deliberately kept.
- [Existing tests assert `60`/`70` for untouched tiles] → Update `tests/GameTest.elm` encoding tests to expect `remainingCycles` and replace the "untouched ... encode 0" test.
- [Any external consumer assuming `0` = unhit for mineable tiles] → Only `src/port.js` decodes mineable digits; minimap/map use tile kind colour, not the damage digit.
