# manual-levels Specification

## Purpose

Defines how a manual level is started and played in the game: its grid-supplied tile content, out-of-grid blocking, and unchanged run rules.

## Requirements

### Requirement: Starting a manual level from the LEVELS screen
Activating a manual level's control on the `LEVELS` screen SHALL begin a run on the playing screen using that level's grid, start coordinate and station anchor, with the same starting fuel, oxygen, turn 0, empty queue, status playing and starting dialogue as a seeded run. No seed-based tile generation, starting ring or corridor SHALL apply. Manual-level runs SHALL save and resume through their own save slot, separate from the seeded save (see `state-persistence`).

#### Scenario: Selecting a level starts it
- **WHEN** the player activates a manual level on the `LEVELS` screen
- **THEN** the playing screen is shown with the ship at the level's start coordinate, starting fuel and oxygen, turn 0, an empty queue, status playing and the starting dialogue active

#### Scenario: Level tiles come from the grid only
- **WHEN** a manual level is played and its tile at a grid coordinate is empty
- **THEN** that tile is empty even where seeded generation would have placed debris or ice

#### Scenario: No ring or corridor in a manual level
- **WHEN** a manual level is played
- **THEN** no mineable debris or ice is placed at the seeded ring coordinates and no corridor is carved through the grid other than the tiles the level defines

### Requirement: Out-of-grid coordinates block movement
In a manual level, any coordinate outside the level's grid SHALL block movement and path finding like debris, whether or not that tile is known, so the ship never enters or routes through it. The station glide SHALL keep its destination footprint inside the grid.

#### Scenario: Move off the grid is blocked
- **WHEN** the ship is on a grid edge tile and the player queues a move off the grid
- **THEN** the move is blocked and the ship does not enter the out-of-grid coordinate

#### Scenario: Paths stay inside the grid
- **WHEN** a path is computed between two grid tiles in a manual level
- **THEN** every tile of the path is inside the grid and no out-of-grid coordinate is used

#### Scenario: Unseen out-of-grid tile still blocks
- **WHEN** an out-of-grid tile is not known and a queued move targets it
- **THEN** the move is still blocked

### Requirement: Manual level keeps the standard run rules
Playing a manual level SHALL keep the existing fog of war and scan reveal, fuel and oxygen clocks, mining yields and hit counts, station docking and upgrades, freighter build mode, save/continue and result screen rules exactly as in a seeded run.

#### Scenario: Fog of war applies in a manual level
- **WHEN** a manual level starts
- **THEN** only the start tile and the tiles revealed by the standard rules are known, and the rest of the grid is unseen

#### Scenario: Resources drain as usual
- **WHEN** the player submits a turn in a manual level
- **THEN** oxygen drops by one and the turn counter advances as in a seeded run

#### Scenario: Station docking works as usual
- **WHEN** the ship enters the manual level's station footprint from a non-station tile
- **THEN** the run docks as in a seeded run

#### Scenario: Manual level run resumes from its own save
- **WHEN** a manual level run has been saved and the player reloads the page and activates CONTINUE on that level's `LEVELS` row
- **THEN** the run resumes at the saved resting state on that level's grid and the seeded save is unchanged
