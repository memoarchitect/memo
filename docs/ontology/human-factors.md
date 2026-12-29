# Human factors

Human-factors analysis explains how people use the device in a real setting and where that interaction can produce an unintended outcome. The user, task, interface and environment all affect the analysis. A task that is clear on a quiet ward can be difficult under movement, poor light or time pressure.

The [Operational layer](operational.md) supplies the task, participant and scenario records. Human-factors analysis references those records and adds possible use errors, their safety consequences and evaluation results. This preserves the task and scenario that an assessment actually examined.

[Element reference and diagram](#element-reference)

## Locate the task and its possible use error

A step (`ScenarioStep`) performed by a `User` is a user task. Its purpose, expected feedback and criticality help explain the interaction. A step whose failure could cause serious harm is also a `CriticalTask`, which records the possible harm and its severity: `action a : ClinicalStep, CriticalTask`. Every step still has these two attributes in 1.x, for models made before 1.3. A scenario selected because of a hazard is a `HazardRelatedUseScenario`, which records why it was selected. `TaskDifficultyAssessment` records the physical, cognitive and other demands for a stated population and environment.

<a id="useerror"></a>

`UseError` records an action or omission that leads to an unintended outcome. Use `CommitsUseError` from the task to that record. Then connect the possible safety consequence through the hazard chain. A use error is not a component failure, even when both can lead to the same harm.

[![The task belongs to the clinician. The use error identifies a possible omission during that task.](../assets/modeling/monitor-task.svg){ .memo-presentation-graphic }](../assets/modeling/monitor-task.svg)

```sysml
package condition_monitor_usability {
    private import memo::*;

    action acknowledgeIndication : OperativeAction {
        attribute :>> criticality = CriticalityKind::high;
        attribute :>> taskGoal = "Confirm recognition of the abnormal condition";
        attribute :>> feedbackExpected = "Show that acknowledgement was received";
    }
    part clinician : User {
        perform acknowledgeIndication;
    }
    part acknowledgeWithoutAssessment : UseError;

    connection : CommitsUseError
        connect acknowledgeIndication to acknowledgeWithoutAssessment;
}
```

In this example, `CommitsUseError` identifies the task where acknowledgement without assessment could occur. The relationship locates a possible error; it does not record an observed event. An evaluation must identify the scenario, participants and interface version it examined.

## Separate misuse from intended operation

<a id="reasonablyforeseeablemisuse"></a>

`ReasonablyForeseeableMisuse` describes use outside the intended use that can reasonably be anticipated. Record the behavior and context, then connect it to the relevant hazardous situation through `Causes`.

Misuse and use error are different descriptions. A use error concerns an unintended interaction outcome. Misuse concerns foreseeable use outside the intended purpose. Analyze the resulting safety chain rather than assume that either label establishes the risk estimate.

## Connect the control to the interface and evaluation

The implementation can reduce the chance or consequence of an error through a clearer indication, guarded control or another risk control. `ControlImplementedBy` connects the control to its implementing design. `ErrorAtElement` can locate the use error at the affected interface element.

Keep the control linked to the actual `UIElement` or physical operator interface. The evaluation should identify the interface version used by its participants. If a control changes position, label or behavior, the reviewer needs to determine whether the earlier assessment still applies.

Use `ValidationCase` to specify the evaluation method, participant involvement, clinical context and acceptance criteria. `MemoEvidence` can record formative or usability-validation evidence with participant profile, count, method, findings and resulting design changes. Evidence is not interchangeable with the planned case.

The [human-factors API](../sysml-api/assurance/human_factors/memo_human_factors.md) records the exact declarations. [Verification and validation](verification-validation.md) explains how cases and evidence connect to the engineering claims.

<!-- element-reference:start -->
## Element reference

<!-- layer-element-overview:start -->
[![All elements in the human factors, grouped by purpose, with their SysML kinds and parent types.](../assets/ontology/elements-human-factors.svg){ .memo-presentation-graphic }](../assets/ontology/elements-human-factors.svg)

[How to read the diagrams](foundations/index.md#how-to-read-the-figures).

[Open the diagram](../assets/ontology/elements-human-factors.svg) · [Download the editable diagrams](../assets/ontology/layer-element-overviews.drawio)
<!-- layer-element-overview:end -->

### Critical tasks and use scenarios

| Element | Description | Declaration |
| --- | --- | --- |
| <span id="criticaltask"></span>[`CriticalTask`](#criticaltask) | A step whose failure could cause serious harm, with that harm and its severity. | [API](../sysml-api/assurance/human_factors/memo_human_factors.md#criticaltask) |
| <span id="hazardrelatedusescenario"></span>[`HazardRelatedUseScenario`](#hazardrelatedusescenario) | A use scenario that can lead to a hazardous situation, with the reason it was selected. | [API](../sysml-api/assurance/human_factors/memo_human_factors.md#hazardrelatedusescenario) |

### Use errors and foreseeable misuse

| Element | Description | Declaration |
| --- | --- | --- |
| [`UseError`](#useerror) | An action or omission producing an unintended interaction outcome, linked to the affected task and interface. | [API](../sysml-api/assurance/human_factors/memo_human_factors.md#useerror) |
| [`ReasonablyForeseeableMisuse`](#reasonablyforeseeablemisuse) | Foreseeable use outside the intended purpose; declared in safety and risk and used in human-factors analysis. | [API](../sysml-api/assurance/safety_risk/memo_risk.md#reasonablyforeseeablemisuse) |

The [SysML reference](../sysml-api/index.md) also lists relationship definitions and enumeration values.
<!-- element-reference:end -->
