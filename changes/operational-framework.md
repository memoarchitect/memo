---
ontology: major
---
The operational layer no longer holds fields of single disciplines. A model that sets one of these fields has to move it:

- `potentialHarm` and `severityIfFailed` were on every step. They are now on `CriticalTask` (human factors). Give the step this type as well: `action a : ClinicalStep, CriticalTask`.
- `selectionRationale` was on `OperativeScenario`. It is now on `HazardRelatedUseScenario` (human factors), which is an operative scenario.
- `securityObjective`, `abuseCase` and `defaultCategory` were on `OperativeScenario`. They are now on `AttackPath` (cybersecurity).
- `verificationEnvironment` and `stimulusSummary` were on `OperativeScenario`. `TestScenario` has them.
- `actorDescription`, `assumptionSummary` and `guaranteeSummary` were on `OperativeScenario`. `Requirement` has them.
