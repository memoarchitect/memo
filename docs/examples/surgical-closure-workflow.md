# Surgical workflow modeling: sleeve gastrectomy

This tutorial models one illustrative operation end to end: a laparoscopic
sleeve gastrectomy. It is a modeling example, not a clinical protocol. It describes the clinical actions and resources before selecting a device or implementation.

```mermaid
flowchart LR
    U["Clinical use case\nPerform sleeve gastrectomy"] --> W["Clinical workflow\nTime-out → access → mobilise → create sleeve → assess → handover"]
    W --> N["Nominal scenario\nPerforms the seven activities in order"]
    W --> R["Alternate scenario\nStaple-line bleeding"]
    R --> RA["Own operational activity\nRecognize → control → reassess → escalate"]
```

The code below is included from the example's source, so it is the model as it
compiles.

## The clinical use case and setting

The use case records what the operation must achieve, the people involved and the operating-room context.
It is one `ClinicalUseCase`: its actors are native `actor` features, its
setting is the `useContext` it references, and a need `Motivates` it.

```sysml
--8<-- "examples/surgical-closure-workflow/model/catalog/surgical_closure_workflow.sysml:use-case"
```

## A critical task inside the operation

The sleeve-creation activity contains the safety-relevant task, `taskCreateStapleLine`.
That task is an `OperativeAction` with high `criticality`, which makes it a critical task. It states its purpose, possible harm and the harm's severity.
Native `first … then` successions order its four steps: confirm anatomy, create the staple line, inspect for bleeding and assess integrity.

```sysml
--8<-- "examples/surgical-closure-workflow/model/catalog/surgical_closure_workflow.sysml:critical-task"
```

## The workflow and its scenarios

`wfSleeveGastrectomy` is a `ClinicalWorkflow`. It owns two scenarios. The nominal scenario performs the seven
procedure activities and orders them with successions. The recovery scenario is
an `alternate` path for staple-line bleeding, and it owns its own activity:
recognize, control, reassess, then escalate if needed. It is not a copy of the
full surgical workflow.

```sysml
--8<-- "examples/surgical-closure-workflow/model/catalog/surgical_closure_workflow.sysml:workflow"
```

Each scenario refines the use case it is a path of, and the workflow realizes
it:

```sysml
--8<-- "examples/surgical-closure-workflow/model/catalog/surgical_closure_workflow.sysml:refines"
```

## The procedure

The procedure is a separate element, a `ClinicalProcedure` from the clinical
extension. It has the workflow, and says what it treats, where, and how the team
knows it is done.

```sysml
--8<-- "examples/surgical-closure-workflow/model/catalog/surgical_closure_workflow.sysml:procedure"
```

## What this example deliberately does not model

This is an operational surgical-workflow model. It stops at clinical work,
tasks, workflow steps, scenarios, and action flows. A later model may link a selected scenario to functions, devices, requirements, hazards or evidence.
Add those elements only to answer a real review question.

Open the [source model](https://github.com/memoarchitect/memo/tree/main/examples/surgical-closure-workflow)
to inspect the full workflow and both scenario paths.

<a id="where-this-sits-in-memo"></a>

## Model coverage

| Part of the ontology | Definitions it uses | Reference |
| --- | --- | --- |
| Operational | `ClinicalUseCase`, `OperativeAction`, `OperativeScenario`, `UseContext`, `User` | [Operational](../ontology/operational.md) |
| Logical | `System` | [Logical](../ontology/logical.md) |
| Requirements | `Need` | [Requirements](../ontology/requirements.md) |
| Verification and validation | `ValidationCase` | [Verification and validation](../ontology/verification-validation.md) |
| Views and methodology | `MemoOperationalFlowView`, `ModelMethodBinding` | [Views and methodology](../reference/areas/viewpoints.md) |

**MEMO relationships it uses:** `HeldBy`, `Motivates`, `RealizesUseCase`, `Validates`. See [Relationships](../reference/building-blocks.md#relationships) for what each one claims and which ends are legal.

**Native SysML relationships it uses:** `actor`, `subject`, `perform`, `dependency`, `#refinement`, succession (`first … then`), `expose`.

**Architecture layers it does not populate:** functional, implementation, realization.
