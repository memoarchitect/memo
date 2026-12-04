# Assurance

The assurance model contains requirements, risk analyses, controls, assessment procedures and results. These records refer to the device elements being assessed. A software requirement can refer to a function; a use-error analysis can refer to an operator task and its UI; a test result can identify a deployed configuration.

For a changed software version, review which requirements and controls are affected and whether existing assessments still apply. The links identify the relevant records; the procedures, observations and tested configuration determine what has been established.

## What each discipline describes

[Requirements](../requirements.md) describes needs, their sources and the resulting design obligations. For a monitor, a need to recognize an abnormal condition can lead to a requirement for the indication to begin within a specified time. Derivation identifies the source; satisfaction identifies the proposed design response.

[Safety and risk](../safety-risk.md) describes how harm can occur, estimates the associated risk and records control measures. A missed indication could delay treatment. The analysis must describe the circumstances leading to exposure, the possible harm and the basis of the risk estimate. It can then identify a control and the design element implementing it.

[Human factors](../human-factors.md) describes users, tasks, use errors and assessments in the intended use environment. It can examine whether a clinician notices and understands the indication under expected lighting, noise and workload. Its records connect the task and possible use error to the relevant UI and control.

[Cybersecurity](../cybersecurity.md) describes assets, trust boundaries, threats, weaknesses and security controls. For a connected monitor, it can examine whether unauthorized changes could affect the indication. The security analysis can refer to the same interface and software as the safety analysis while recording its own attack conditions and assessment.

[Verification and validation](../verification-validation.md) describes the planned assessments and their evidence. Verification checks specified obligations. Validation assesses whether the system meets user needs in the intended context. A case states the method and acceptance criteria; a run records what happened to a particular item and configuration.

## How the records are connected

For the monitor's indication, a `Requirement` can specify the allowed delay. Native `satisfy` identifies the function or implementation intended to meet it. A `VerificationCase` identifies the check and its acceptance criterion. `ProducesEvidence` connects that case to a `TestRun`, which records the observed result.

The risk analysis can also identify a `RiskControlMeasure`. `Mitigates` connects it to the relevant risk analysis element, and `ControlImplementedBy` identifies its implementation. Its verification must assess the control's intended effect, which may require a different test from the indication-delay test.

These relationships record derivation, implementation and assessment separately. A passing delay test, for example, does not establish that a clinician will notice the indication. That conclusion needs evidence from an assessment with an appropriate user population, task and environment.

Each discipline page explains the records and relationships used for that analysis. The [architecture pages](../architecture/index.md) explain the device elements to which those records refer.
