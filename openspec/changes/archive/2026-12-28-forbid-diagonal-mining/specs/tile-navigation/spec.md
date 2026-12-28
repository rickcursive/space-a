# Spec Delta

## MODIFIED Requirements

### Requirement: Clicking a reachable mineable tile queues path and mining
Clicking or tapping a known mineable tile while interactive mode is on and no ability is armed SHALL append the shortest cardinal path from the queue end to a tile within laser range of the mineable tile followed by `Laser` targeting that tile, never exceeding the action limit N, and SHALL resolve as ordinary queue actions. Laser range SHALL be the cross of radius `1 + laser level` around the ship: a tile within range shares the ship's row or column and is at most that many tiles away, so diagonal tiles are never within range. A mineable tile with no tile within laser range reachable within the remaining slots minus one SHALL NOT be committable this way.

#### Scenario: Clicking a distant mineable tile queues path plus laser
- **WHEN** no ability is armed and the player clicks a known mineable tile whose firing tile is reachable within the remaining slots minus one
- **THEN** the path moves to that firing tile followed by `Laser` on the mineable tile are appended to the queue

#### Scenario: Clicking an adjacent mineable tile queues only laser
- **WHEN** no ability is armed and the player clicks a known mineable tile adjacent to the queue end with a free action slot
- **THEN** only `Laser` on that mineable tile is appended to the queue

#### Scenario: Out-of-range mineable tile is not committable
- **WHEN** no ability is armed and the player clicks a known mineable tile with no tile within laser range reachable within the remaining slots minus one
- **THEN** no path or action is appended and the queue is unchanged

#### Scenario: A diagonal mineable tile is not committable
- **WHEN** no ability is armed at laser level 1 (range 2) and the player clicks a known mineable tile whose only reachable neighbours are diagonal to it
- **THEN** no path or action is appended and the queue is unchanged
