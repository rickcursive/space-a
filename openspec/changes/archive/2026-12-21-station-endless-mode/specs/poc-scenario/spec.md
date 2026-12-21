# Spec Delta

## REMOVED Requirements

### Requirement: Docking wins
Reaching the station tile ends the turn's resolution immediately: remaining queued actions do not execute, the world still ticks once, and the game SHALL be won, even if fuel or oxygen reached zero on that tick. During real-time resolution the remaining actions SHALL be skipped, the tick SHALL still play as the final phase, and the result SHALL be the same won state.

**Reason**: Reaching the station is no longer the end of the run; it opens the station screen and the endless extraction loop (see `station-hub`).

**Migration**: The queue-still-stops-on-arrival and safe-docking behavior moves to the `station-hub` capability (Station screen on docking, Free oxygen refill on docking). The `Won` status and the `DOCKED` result are removed; runs end only by `Lost` or `END RUN`.
