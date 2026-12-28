# Spec Delta

## MODIFIED Requirements

### Requirement: Ice yields respect tank capacity
A laser hit on ice SHALL add only as much fuel and oxygen as the remaining room in each tank, reporting the amount actually added in the floating gain, the pickup log entry and the flying sprite. A resource with no room left in its tank SHALL NOT be logged or floated for that hit, while the hit still consumes a cycle and its exhaustion scrap still applies.

#### Scenario: Ice hit at full tank logs and floats no resource
- **WHEN** a laser hit on ice occurs while fuel and oxygen are both at their maximum
- **THEN** neither tank changes, no fuel or oxygen gain is logged or floated, and the tile still takes the hit and any exhaustion scrap

#### Scenario: Partial room caps the logged amount
- **WHEN** a laser hit on ice rolls 4 fuel while fuel is 2 below its maximum
- **THEN** fuel increases by 2, the floating gain shows `+2` in the fuel colour and the pickup log entry shows the fuel icon followed by `+2`

#### Scenario: Only the resource with room is reported
- **WHEN** a laser hit on ice has room for oxygen but fuel is at its maximum
- **THEN** the fuel entry is omitted and the oxygen entry shows the amount added
