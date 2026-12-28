# Spec Delta

## MODIFIED Requirements

### Requirement: Build mode and placed parts save on placement and turn end
Saving SHALL happen when a freighter part is placed and when a turn ends from the build view, so placements and their scrap cost are not lost across a reload. Build mode itself and the armed part kind SHALL NOT be persisted: a restored run always resumes in the ship view (the spaceship tab active).

#### Scenario: Placement is saved
- **WHEN** the player places a freighter part and then reloads the page
- **THEN** `CONTINUE` restores the run with that part present and the scrap already deducted

#### Scenario: Build mode is not restored
- **WHEN** a run is saved while build mode is active and is later restored
- **THEN** the restored run shows the ship view (spaceship tab active) and not the build view
