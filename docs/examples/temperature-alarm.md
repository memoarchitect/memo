# Temperature Alarm: a small, complete model

The Temperature Alarm example models a nurse responding to an abnormal reading. It connects the detection function and display to the acknowledgement task, a possible use error and its risk control. The excerpts below explain how those records refer to the same task and design.

| File | Role |
| --- | --- |
| `model/systems/temperature_alarm/arch/logical/temperature_alarm.sysml` | model elements and relationships |
| `model/systems/temperature_alarm/viewpoints/logical/views/temperature_alarm_overview.sysml` | the diagram view |
| `model/methodology/project.sysml` | the project's entrypoint and its methodology |

The code below is included from those files, so it is the model as it compiles.

```mermaid
flowchart LR
    U["ICU nurse"] --> UC["Monitor patient temperature"]
    UC --> F["Detect temperature deviation"]
    F --> A["Temperature alarm banner"]
    A --> T["Assess and acknowledge"]
    T --> E["Silence without assessment"]
    E --> H["Undetected deviation"]
    C["Auto re-annunciation"] --> H
    C --> A
    F --> V["Alarm-latency test"] --> EV["Test report"]
    T --> UV["Usability validation"]
```

## Clinical purpose and human work

The clinical use case is stated once, and the nurse is its `actor`, the
native SysML way to say who pursues a use case. The acknowledgement activity contains the safety-relevant task.
`taskAckAlarm` is an `OperativeAction` with high `criticality`.
It states its purpose, possible harm on failure and the harm's severity. A critical task is an operative action marked that way,
not a separate kind of element.

```sysml
--8<-- "examples/temperature-alarm/model/systems/temperature_alarm/arch/logical/temperature_alarm.sysml:operational"
```

## System responsibility and logical channel

`fnDetectDeviation` is the technology-independent responsibility. It is
allocated with native `allocate` to `chMonitor`, a logical channel whose role
is to monitor. The monitor states that it fails independently of the primary
measurement channel, and why (`IndependentOf`, with its basis). The model can
later realize the channel in software or hardware without changing the
functional claim.

```sysml
--8<-- "examples/temperature-alarm/model/systems/temperature_alarm/arch/logical/temperature_alarm.sysml:functional"
```

```sysml
--8<-- "examples/temperature-alarm/model/systems/temperature_alarm/arch/logical/temperature_alarm.sysml:logical"
```

## Alarm interaction and safety control

The alarm banner is an element of the bedside display. It triggers the
acknowledge action, and the display supports the nurse's task with a native
`dependency`. The example uses the following relationships to locate the possible use error and the intended control:

- `CommitsUseError` identifies the task where the use error can occur.
- `Causes` connects the use error to the hazard.
- `Mitigates` connects the risk control to the hazard.
- `ControlImplementedBy` connects the control to the banner.

```sysml
--8<-- "examples/temperature-alarm/model/systems/temperature_alarm/arch/logical/temperature_alarm.sysml:implementation"
```

```sysml
--8<-- "examples/temperature-alarm/model/systems/temperature_alarm/arch/logical/temperature_alarm.sysml:risk-chain"
```

## Evidence is separate from the design

The latency test checks the detection function: it is a `VerificationCase`
whose `subject` is the function and which performs a latency scenario. The
summative usability test checks the nurse's task: it is a `ValidationCase` that
the task `Validates`. They are different claims, so they are different
elements, and each `ProducesEvidence`: a `MemoEvidence` whose `evidenceKind`
says what it is.

```sysml
--8<-- "examples/temperature-alarm/model/systems/temperature_alarm/arch/logical/temperature_alarm.sysml:verification-validation"
```

## The viewpoint does not duplicate the model

The overview view exposes the catalog. It selects and presents existing
elements; it does not introduce a second temperature-alarm architecture.

```sysml
--8<-- "examples/temperature-alarm/model/systems/temperature_alarm/viewpoints/logical/views/temperature_alarm_overview.sysml"
```

The [full model source](https://github.com/memoarchitect/memo/tree/main/examples/temperature-alarm/model)
also holds the illustrative requirement, hazardous situation, harm and second
verification case, which these excerpts leave out.

<a id="where-this-sits-in-memo"></a>

## Model coverage

| Part of the ontology | Definitions it uses | Reference |
| --- | --- | --- |
| Operational | `OperativeAction`, `OperativeScenario`, `OperationalUseCase`, `User` | [Operational](../ontology/operational.md) |
| Functional | `SystemFunction` | [Functional](../ontology/functional.md) |
| Logical | `LogicalComponent`, `System` | [Logical](../ontology/logical.md) |
| Implementation | `UIAction`, `UIElement`, `UserInterface` | [Implementation](../ontology/implementation.md) |
| Requirements | `Requirement` | [Requirements](../ontology/requirements.md) |
| Safety and risk | `Harm`, `Hazard`, `HazardousSituation`, `RiskControlMeasure` | [Safety and risk](../ontology/safety-risk.md) |
| Human factors | `UseError` | [Human factors](../ontology/human-factors.md) |
| Verification and validation | `ValidationCase`, `VerificationCase` | [Verification and validation](../ontology/verification-validation.md) |
| Core | `MemoEvidence` | [Core](../reference/areas/core.md) |
| Views and methodology | `MemoBlockDefinitionView`, `ModelMethodBinding` | [Views and methodology](../reference/areas/viewpoints.md) |

**MEMO relationships it uses:** `Causes`, `CommitsUseError`, `ControlImplementedBy`, `DerivesFrom`, `ElementTriggersAction`, `IndependentOf`, `Mitigates`, `ProducesEvidence`, `TracesRisk`, `Validates`. See [Relationships](../reference/building-blocks.md#relationships) for what each one claims and which ends are legal.

**Native SysML relationships it uses:** `actor`, `subject`, `perform`, `allocate`, `satisfy`, `dependency`, `expose`.

**Architecture layers it does not populate:** realization.
