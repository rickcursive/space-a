# Tasks

## 1. Hop ladder

- [ ] 1.1 Add `stationHops : Int` to `Model` (0 at run start) and verify a new run starts with 0 hops and the existing tests compile
- [ ] 1.2 Make `stationReach` a function of the hop count: `32 + 16 * hops`, used by `stationGlidePath`, and verify with tests that hop 0's glide lands 32 tiles away and hop 1's lands 48
- [ ] 1.3 Make the undock handler always glide (replace the `stationAnchor == stationCoord` guard), increment `stationHops` on undock, and verify the existing later-undock tests are updated and a second undock glides the station again
- [ ] 1.4 Add `stationHops` to `SavedRun`, its encoder and decoder, bump `saveVersion` to 3, and verify save/restore keeps the hop count and that a version-2 save is ignored
- [ ] 1.5 Add tests for repeated glides clearing every old footprint and keeping the earlier cleared tiles empty, and verify they pass

## 2. Ping ability

- [ ] 2.1 Add the `Ping` constructor to `Action`, wire it to ability slot 2 (`ability-bar` payload), and verify the slot shows the Ping icon and arms/disarms like Scan
- [ ] 2.2 Add a `PingPhase` to `Phase` and a ping execution path that leaves the ship, tiles and visited set unchanged while ticking the turn, and verify the "Ping reveals no tiles" and "Ping costs a turn" tests pass
- [ ] 2.3 Add the ping marker to the queue preview/committed marks and verify the `[East, Ping, East]` marker test passes

## 3. Ping signal rendering

- [ ] 3.1 Add the distance-to-station classification into four ordered steps (`cold`, `cool`, `warm`, `hot`, hot within a small radius) and verify a unit test covers each step
- [ ] 3.2 Add the ping flash cue to `DrawView`/`CueView` and draw it in `src/port.js` on the ship (plus the Ping slot icon), and verify the flash appears for one beat and leaves the world, fog and map unchanged
- [ ] 3.3 Add tests for the four ping colour steps and the no-state-change flash, and verify they pass

## 4. Verification

- [ ] 4.1 Run `devenv test` and `devenv shell --no-tui -- build` and verify all tests pass and the build succeeds
- [ ] 4.2 Run `openspec validate station-hop-ladder --strict` and verify the change is valid
