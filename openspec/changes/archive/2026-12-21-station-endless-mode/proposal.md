# Proposal

## Why

Reaching the space station is currently the win condition: the station is a single finish line at a fixed 16 tiles east of the start, and the guaranteed corridor means the run is essentially a straight walk. All the systems built for a larger game — the infinite seeded grid, fog of war, `Scan`, salvage, debris, real-time turn playback — stop being used the moment the player docks.

This change makes the station a home base instead of an ending: reaching it opens a station menu, and undocking starts the endless extraction loop where the world beyond the corridor is the actual game. The station is intended to grow into a shop; this change keeps it simple with a free oxygen refill, a fuel refill paid in salvage parts, and an option to end the run.

## What Changes

- **Station landing opens a station screen instead of ending the run.** When the ship arrives on the station tile and the turn's execution (including the tick) finishes, the game shows a `STATION` menu over the frozen world with `REFUEL`, `UNDOCK` and `END RUN`.
- **Oxygen refills for free on every dock.** Docking restores oxygen to the starting amount at no cost. A docking tick that brings fuel or oxygen to zero does not lose the run.
- **Fuel refill costs salvage parts.** `REFUEL` restores fuel to the starting amount for 3 salvage parts; it is disabled when fuel is already full or fewer than 3 parts are held.
- **Salvage pickups yield a salvage part.** Every fuel or oxygen salvage pickup still restores its resource (+2) and now also adds 1 salvage part. A run starts with 0 salvage parts.
- **The run no longer has a win state.** `Won` is removed: the only automatic run-ending outcome is `Lost` (fuel or oxygen reaches zero away from the station). `END RUN` from the station menu ends the run voluntarily on the result screen.
- **The ship can leave the station.** Queued moves off the station tile execute normally after undocking; the queue-stops-at-station rule applies on arrival only.
- **HUD shows salvage parts.** The bottom HUD bar gains a salvage-parts counter next to fuel and oxygen, and the station screen is drawn and hit-tested like the existing menu screens.
- **Dialogue and help text reflect the new goal.** The starting dialogue and how-to-play panel describe reaching the station as the start of the mission (base and refuelling), not the end of the run.
- Out of scope: the station shop and upgrades (a later spec), any new tile kinds, fuel/oxygen capacity upgrades, or a new win condition.

## Capabilities

### New Capabilities
- `station-hub`: the station as a base: docking and the station menu, free oxygen refill, paid fuel refill with salvage parts, undocking, ending the run, and salvage parts as the station currency.

### Modified Capabilities
- `poc-scenario`: docking no longer wins; the station is a safe harbor; salvage pickups also grant a salvage part; resource depletion loses only away from the station.
- `game-flow`: the result screen is for `GAME OVER` (lost) and voluntary `END RUN`; the station screen joins the canvas screen lifecycle; help text goal updated.
- `world-grid`: the guaranteed corridor and scheduled corridor salvage are tuned for reaching the station, not winning; the station tile rules stay the same.
- `turn-queue`: the queue stops on arriving at the station (opening the station screen), and moves off the station tile are allowed after undocking.
- `start-dialogue`: the starting dialogue frames reaching the station as the start of the mission and mentions salvage parts.
- `canvas-hud`: HUD salvage-parts counter, station screen drawing and hit-testing, and salvage pickup feedback showing the part gained.

## Impact

- `src/Main.elm`: `Status` loses `Won`; `Screen` gains `ScreenStation`; `Model` gains `parts`; `evaluate` drops the station win; `stepWithEvents`/`previewStep` stop freezing the ship on `stationCoord`; `moveWithEvents` adds a part per pickup; station actions (`Refuel`, `Undock`, `End run`) handled in `updateScreen`; `drawView` adds the parts counter, station screen payload, and result stats.
- `src/port.js`: HUD layout and drawing for the salvage-parts counter; station screen rendered like the result screen (dim overlay over the frozen world); hit-testing through the existing screen button path.
- `tests/GameTest.elm`: update win/docking tests to the station flow; add tests for parts, refuel cost/disabled rules, free oxygen refill, undock movement, end run, and station screen payloads.
- `openspec/specs/`: synced main specs for the capabilities above; shop/upgrades deferred to a later change.
