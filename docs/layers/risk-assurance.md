# GPCA risk and assessment

The GPCA risk model includes opioid over-infusion as a hazard. Lockout and maximum-dose enforcement are proposed controls. The model relates those controls to the design and to assessment records, so the review can examine what is implemented and how it will be checked.

## Safety-risk chain (ISO 14971)

`overdoseHazard` (`HZ-001`) identifies the hazard. `lockoutControl` (`RC-001`) records lockout and maximum-dose enforcement. `Mitigates` connects the control to the hazard, and the remaining risk records describe the exposure, possible harm and evaluations.

Read the hazard, circumstances of exposure and risk estimate together. A control link alone does not explain the initial risk or establish the remaining risk after implementation. The [Safety and risk page](../ontology/safety-risk.md) explains those records and their relationships.

## Human factors (IEC 62366-1, FDA HF guidance)

The example distinguishes the patient requesting a bolus from the nurse configuring therapy. Their training and tasks differ. It also records bolus-by-proxy misuse and related use errors in the operational context.

The review must identify which user action and circumstances an assessment examines. A test of software lockout does not establish that the intended users can configure therapy correctly. See [Human factors](../ontology/human-factors.md) for linking tasks, use errors, controls and evaluation records.

## Cybersecurity chain

Security-related conditions can affect the same dose-control behavior. Assess the affected asset, interface or software version and the conditions under which a threat could act. Link a safety consequence through `ImpactsSafety` when applicable.

The [Cybersecurity page](../ontology/cybersecurity.md) explains those records. Their presence in a model does not establish that every possible attack path has been assessed.

## V&V and evidence

`vcLockout` (`VER-002`) names the lockout control, infusion-manager module and limit-enforcement function as subjects. Its objectives include `reqCs25`, `guaranteeLockoutPreventsBolus` and `tcBolusResponse`. Its acceptance criterion excludes initiation of a patient bolus while lockout or maximum-bolus constraints are active.

`ProducesEvidence` connects the case to `evidenceLockout` (`EVD-001`). The source declares that evidence record as development-stage and draft. It does not report a completed passing execution. An actual assessment must record the tested configuration, procedure and observations.

The [lockout example](../what/closed-thread.md) explains the case and evidence in more detail. [Verification and validation](../ontology/verification-validation.md) explains how to distinguish assessment plans, coverage and results.

<a id="continue-the-story"></a>

## Further reading

Return to the [GPCA case study](../case-studies/gpca/index.md) to examine its viewpoints and views. Use the [ontology](../ontology/index.md) for the definitions referenced throughout this walkthrough.
