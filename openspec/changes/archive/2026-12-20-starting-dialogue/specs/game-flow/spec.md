# Spec Delta

## MODIFIED Requirements

### Requirement: Start begins a run with a fresh random seed
Activating `START` on the title screen SHALL begin a new run on a fresh world seed drawn at random from the browser, leaving the title screen for the playing screen. Each new run (first start, play again) SHALL draw a new seed so maps differ between runs. World generation SHALL remain a pure function of the seed. The new run SHALL open with the starting dialogue active before the HUD controls become usable.

#### Scenario: Start begins playing
- **WHEN** the player activates `START` on the title screen
- **THEN** the game enters the playing screen with the ship at the start tile, the starting fuel and oxygen, turn 0, an empty queue, status playing, and the starting dialogue active

#### Scenario: Start draws a fresh seed
- **WHEN** a run is started
- **THEN** the run uses a seed obtained from the browser's random source rather than a fixed constant

#### Scenario: Consecutive runs may differ
- **WHEN** the player starts a run, finishes it, and plays again
- **THEN** the second run is generated from a newly drawn seed, so its map may differ from the first

#### Scenario: Same seed reproduces the same world
- **WHEN** two runs are initialised with the same seed
- **THEN** both generate identical tile content at every coordinate

### Requirement: Play again starts a new run
Activating `PLAY AGAIN` on the result screen SHALL start a new run with a freshly drawn random seed, as if `START` had been pressed: starting resources, turn 0, empty queue, and status playing, with the starting dialogue active again before the HUD controls become usable.

#### Scenario: Play again resets the run
- **WHEN** the player activates `PLAY AGAIN` on the result screen
- **THEN** a new run begins on the playing screen with starting fuel and oxygen, turn 0, an empty queue, no known tiles beyond the start and station, status playing, and the starting dialogue active

#### Scenario: Play again uses a new seed
- **WHEN** the player activates `PLAY AGAIN`
- **THEN** the new run uses a newly drawn seed rather than the finished run's seed
