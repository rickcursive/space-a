# Spec Delta

## ADDED Requirements

### Requirement: Tutorial preference is persisted
The tutorial preference SHALL be stored in browser local storage under its own key, separate from the saved run, and restored when the page loads. A missing or unreadable preference value SHALL mean the tutorial is enabled. The preference SHALL survive page reloads, run endings, new runs and `START` / `PLAY AGAIN`, and SHALL NOT be cleared when the saved run is cleared.

#### Scenario: Preference defaults to tutorial enabled
- **WHEN** the page loads with no stored tutorial preference, or with an unreadable value
- **THEN** the tutorial preference is enabled and the title screen toggle reads `Tutorial: on`

#### Scenario: Preference survives a reload
- **WHEN** the player turns the tutorial preference off and reloads the page
- **THEN** the preference is still off and the title screen toggle reads `Tutorial: off`

#### Scenario: Preference is independent of the saved run
- **WHEN** the tutorial preference is off and the saved run is cleared (run end, `TITLE` or a new `START`)
- **THEN** the tutorial preference stays off and the next new run skips the tutorial

### Requirement: Skipped tutorial on resumed runs
A saved run SHALL keep its own tutorial state regardless of the tutorial preference. A run saved with a tutorial in progress SHALL resume that tutorial step on `CONTINUE`; a run saved before any turn resolved (seed-only save) SHALL run the tutorial after its starting dialogue only when the tutorial preference is enabled.

#### Scenario: Mid-tutorial save resumes the tutorial step
- **WHEN** a run was saved while its tutorial was in progress and the tutorial preference is disabled, and the player activates `CONTINUE`
- **THEN** the tutorial resumes at the saved step with the same shown controls and queued-scan flags

#### Scenario: Unturned save honors the tutorial preference
- **WHEN** a run was saved before any turn resolved and the player activates `CONTINUE` with the tutorial preference disabled and dismisses the starting dialogue
- **THEN** no tutorial step, cue, highlight or input gating is shown and the run plays normally

#### Scenario: Unturned save runs the tutorial when enabled
- **WHEN** a run was saved before any turn resolved and the player activates `CONTINUE` with the tutorial preference enabled and dismisses the starting dialogue
- **THEN** the tutorial begins at its path step as usual

## MODIFIED Requirements

### Requirement: Versioned and tolerant storage
The saved run SHALL be stored under a versioned key in local storage. Missing, unreadable, incompatible-version or malformed saves SHALL be ignored without error, leaving the title screen with `START`, `HOW TO PLAY` and the tutorial toggle only. The stored tutorial preference SHALL be read independently and SHALL NOT affect whether a saved run is accepted.

#### Scenario: No save means no CONTINUE
- **WHEN** the page loads with no saved run
- **THEN** the title screen shows `START`, `HOW TO PLAY` and the tutorial toggle only

#### Scenario: Corrupt save is ignored
- **WHEN** the stored value is malformed or not a valid saved run
- **THEN** the game ignores it and shows the title screen without `CONTINUE`

#### Scenario: Incompatible version is ignored
- **WHEN** the stored value has a different save version
- **THEN** the game ignores it and shows the title screen without `CONTINUE`

#### Scenario: A stored preference does not create CONTINUE
- **WHEN** the page loads with a stored tutorial preference but no saved run
- **THEN** the title screen shows no `CONTINUE` and the tutorial toggle reflects the stored preference
