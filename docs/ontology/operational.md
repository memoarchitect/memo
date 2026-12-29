# Operational layer

The operational layer describes how a device is used. It covers the people involved, the outcome they need, the tasks they perform and the conditions in which they use the device. This provides the context for deciding what the device must do.

[Element reference and diagram](#element-reference)

## How the model is organized

A use case can be carried out through different paths. A task might succeed on the first attempt, or the user might need to correct a problem and try again. The model describes these paths separately so their steps, conditions and assessments can be examined.

MEMO uses a **use case** for what someone wants to achieve and a **workflow** to describe the work supporting it. The workflow contains **scenarios**, each describing one path. A scenario contains the individual **steps**. Users, equipment and assessments are connected to the steps they concern.

## Example: a bedside spot check

A clinician wants to assess a patient's oxygenation. In the normal path, the clinician attaches a probe, reads the result and records it. If the signal is poor, another path includes repositioning the probe before reading again. Both paths belong to the same spot-check workflow.

[![A workflow realizes a use case and contains nominal and alternate scenarios, each with its own steps.](../assets/ontology/operational-structure-example.svg){ .memo-presentation-graphic }](../assets/ontology/operational-structure-example.svg)

The outer box is the workflow. Inside it are two scenarios, each with its own steps. The arrow to the use case is `RealizesUseCase`: it identifies the use case that the workflow supports.

The sections below explain the MEMO definitions used to build this model.




## Use cases: what someone wants to achieve


### UseCase

`UseCase` is the abstract base. Use `ClinicalUseCase` or `OperationalUseCase` in your model. Set `useCaseKind` to `care` for patient care, `service` for device servicing, or another suitable value.

### ClinicalUseCase

Use this for a use case defined without selecting a device. For example, “assess the patient's oxygenation” belongs to the care team. Its subject is an `OperationalEntity`.

### OperationalUseCase

Use this when the use case concerns a selected system, such as obtaining a saturation reading with a particular oximeter. Its subject is a `System` or `SystemOfSystems` usage.

<a id="separate-use-cases-analyses-and-paths"></a>
<a id="write-a-small-operational-model"></a>

## Workflows and scenarios: the paths through the use case


### Workflow

A workflow describes the work supporting a use case. Connect it to that use case with `RealizesUseCase`. The workflow owns its scenarios and resources, and references the use context and environment. It is an abstract base, so choose a clinical or operational workflow.

### ClinicalWorkflow

Pair this with a `ClinicalUseCase`. For the oxygenation example, it describes the spot-check work without selecting an oximeter or entering product-specific time and success estimates.

### OperationalWorkflow

Pair this with an `OperationalUseCase`. It describes the work using the selected oximeter. Its activities can carry duration, resource and success estimates for that product and refine the corresponding clinical steps.

<a id="scenario"></a>
<a id="scenario-base"></a>

### Scenario

Place each path inside its workflow, and use the type of the workflow's level. A nominal spot-check scenario contains attaching the probe, reading the result and recording it. An alternate scenario adds repositioning the probe after a poor signal. Set `scenarioKind` to `nominal` or `alternate`, record its conditions and expected result, and order its steps with native successions.

### ClinicalScenario

A path of a `ClinicalWorkflow`. Its steps are `ClinicalStep` usages, and it names no product.

### OperativeScenario

A path of an `OperationalWorkflow`. Its steps are `OperativeAction` usages, and it can state how likely the path is with the selected system.

`CR-ONT-139` reports a scenario or a step in a workflow of the other level.

<a id="add-resources-estimates-and-assessments"></a>

## Steps and their resources and assessments


### ScenarioStep

The base for a step such as attaching the probe. Define the action once and create a usage in each scenario that needs it. Native `perform` identifies who performs the step. `instruments` identifies the resources used; `targets` identifies what the step acts on. `expectedDuration` and `expectedDifficulty` state how long the step takes and how demanding it is. A function carries the same two values.

### ClinicalStep

Keep a clinical step high level and independent of any system. Where a system takes part, an `OperationalWorkflow` refines the step with a native `#refinement`. A clinical step with no operational workflow is complete.

### OperativeAction

A step of the work done with a system. A user, the system or both perform it. When the system performs it, it performs a `FunctionalFlow`, or one `SystemFunction` when that is enough.

### WorkflowResource

Declare equipment, materials, information or space as resources owned by the workflow. The probe used by the attach step is one example. The step lists that resource in `instruments`, which states a `Uses` link from the step to it. `Uses` is the passive counterpart of `perform`: a person or a system performs a step, and an instrument is used by it. A person is a `User`, which also carries resource-cost properties.

### TaskDifficultyAssessment

Use this for the evidence behind a step's `expectedDifficulty`.

Associate the assessment with the step it assesses using `AssessesDifficulty`: the assessment is the source and the step is the target. For example, an assessment can concern attaching the probe on the poor-signal path.

Record the physical, cognitive, perceptual and other demands, together with the assessor and method. `userPopulation` and `useEnvironment` identify the users and conditions assessed. A different user population or environment can require another assessment of the same step.

[![The clinician performs a step, the step uses a probe, and its difficulty assessment points to that step and references the users and environment.](../assets/ontology/operational-step-assessment.svg){ .memo-presentation-graphic }](../assets/ontology/operational-step-assessment.svg)

### ProbabilityValue

This is the value type of an action's `plannedSuccessProbability` and a scenario's `likelihood`. It accepts values from zero to one. Enter these estimates in the workflow for the selected device. The calculations below use them.

<a id="identify-participants-and-their-roles"></a>
<a id="actor"></a>

## Participants: who performs the steps


### OperationalEntity

Use this for the care team or organization whose work is modeled. It can be the subject of the clinical use case. It is separate from the individual clinician performing a step.

### OperationalParticipant

This abstract base is shared by `User` and `MemoActor`. Select the concrete type that matches the participant.

### User

Represent the clinician as a `User`. Record their role, training and relevant characteristics. A native `actor` role connects them to a use case, and native `perform` connects them to the steps they carry out. A difficulty assessment can reference the user population it assessed.

### MemoActor

Use this for a non-human participant, such as an external system involved in the use case. Reference it from the use case's native `actor` role.

## Context and environment: where the work occurs


### UseContext

Record where the device is used, the applicable jurisdiction and whether it connects to other systems. The use case and workflow can reference the same context record; for example, the hospital ward used for the spot check.

### UseEnvironment

Record physical conditions such as light, noise and temperature. The workflow and `TaskDifficultyAssessment` can reference this environment. This identifies whether the difficulty rating concerns normal ward conditions, poor lighting or another stated environment.

<a id="establish-the-purpose-and-setting"></a>

## Intended use and capabilities


### IntendedUse

Record the device's medical purpose, intended patient population, indication and contraindications. `RequiresCapability` links it to the capabilities needed to support that purpose.

### OperationalCapability

Use this for an ability needed to support the intended use. `EnablesUseCase` identifies the use cases it supports. A capability can support several use cases; the workflows and scenarios describe how they are carried out.

## Supporting definitions

??? info "Calculations"

    The cost, duration and success calculations use the estimates on operational steps and their resources. `HighDemandCount` and `HighestDemand` summarize the task-difficulty assessments.

    <a id="activitiesof"></a>
    <a id="activitycost"></a>
    <a id="scenariocost"></a>
    <a id="finishtime"></a>
    <a id="scenarioduration"></a>
    <a id="scenariosuccess"></a>
    <a id="scenarioweight"></a>
    <a id="procedurecost"></a>
    <a id="procedureduration"></a>
    <a id="highdemandcount"></a>
    <a id="highestdemand"></a>


??? info "Architecture-description records"

    These records describe the architecture documentation. They do not belong to the use-case, workflow or step hierarchy.

    <a id="describe-how-the-architecture-will-be-reviewed"></a>
    <a id="architecturedescription"></a>
    <a id="modelkind"></a>
    <a id="correspondencerule"></a>


<a id="relate-this-page-to-the-modules-diagram"></a>
<a id="memosystem"></a>



## Worked example

The [operational walkthrough](../tutorials/architecture/operational/index.md) shows the SysML declarations and connections. Each element name in the tables links to its source definition.

<!-- element-reference:start -->
## Element reference

<!-- layer-element-overview:start -->
[![All elements in the operational layer, grouped by purpose, with their SysML kinds and parent types.](../assets/ontology/elements-operational.svg){ .memo-presentation-graphic }](../assets/ontology/elements-operational.svg)

[How to read the diagrams](foundations/index.md#how-to-read-the-figures). The filled green arrow shows `AssessesDifficulty`: it links a `TaskDifficultyAssessment` to the `OperativeAction` being assessed.

[Open the diagram](../assets/ontology/elements-operational.svg) · [Download the editable diagrams](../assets/ontology/layer-element-overviews.drawio)
<!-- layer-element-overview:end -->

### Use cases

| Element | What it is | Declaration |
| --- | --- | --- |
| [`UseCase`](#usecase) | The abstract base for what a user or other participant wants to achieve. | [API](../sysml-api/architecture/operational/use_cases/memo_use_cases.md#usecase) |
| [`ClinicalUseCase`](#clinicalusecase) | A use case of the care team, described without choosing a device. | [API](../sysml-api/architecture/operational/use_cases/memo_use_cases_clinical.md#clinicalusecase) |
| [`OperationalUseCase`](#operationalusecase) | A use case carried out with a particular system, such as taking a reading with a monitor. | [API](../sysml-api/architecture/operational/use_cases/memo_use_cases.md#operationalusecase) |

### Workflows and scenarios

| Element | What it is | Declaration |
| --- | --- | --- |
| [`Workflow`](#workflow) | The abstract base for clinical and operational workflows, grouping their setting, resources and scenarios. | [API](../sysml-api/architecture/operational/workflows/memo_workflows.md#workflow) |
| [`ClinicalWorkflow`](#clinicalworkflow) | Clinical work described without selecting a device or assigning product-specific estimates. | [API](../sysml-api/architecture/operational/workflows/memo_workflows_clinical.md#clinicalworkflow) |
| [`OperationalWorkflow`](#operationalworkflow) | How work is done using a selected system, including its resources, duration and success estimates. | [API](../sysml-api/architecture/operational/workflows/memo_workflows.md#operationalworkflow) |
| [`Scenario`](#scenario-base) | The abstract base for one path through a workflow, with its ordered steps. | [API](../sysml-api/architecture/operational/scenarios/memo_scenarios.md#scenario) |
| [`ClinicalScenario`](#clinicalscenario) | One path through a clinical workflow, made of clinical steps. | [API](../sysml-api/architecture/operational/scenarios/memo_scenarios_clinical.md#clinicalscenario) |
| [`OperativeScenario`](#operativescenario) | One path through an operational workflow, made of operative actions. | [API](../sysml-api/architecture/operational/scenarios/memo_scenarios.md#operativescenario) |

### Steps, resources and assessments

| Element | What it is | Declaration |
| --- | --- | --- |
| [`ScenarioStep`](#scenariostep) | The abstract base for a step of a scenario. | [API](../sysml-api/architecture/operational/activities/memo_activities.md#scenariostep) |
| [`ClinicalStep`](#clinicalstep) | A step of a clinical scenario, the same whatever system is used. | [API](../sysml-api/architecture/operational/activities/memo_activities_clinical.md#clinicalstep) |
| [`OperativeAction`](#operativeaction) | A step of an operative scenario, done with a system, such as attaching a probe. | [API](../sysml-api/architecture/operational/activities/memo_activities.md#operativeaction) |
| [`WorkflowResource`](#workflowresource) | Equipment, materials, information or space used by a workflow's actions. | [API](../sysml-api/architecture/operational/workflows/memo_workflows.md#workflowresource) |
| [`TaskDifficultyAssessment`](#taskdifficultyassessment) | An assessment of how hard a task is for particular users in a stated environment. | [API](../sysml-api/architecture/operational/activities/memo_activities.md#taskdifficultyassessment) |
| [`ProbabilityValue`](#probabilityvalue) | A probability between zero and one. | [API](../sysml-api/architecture/operational/activities/memo_activities.md#probabilityvalue) |

### Participants

| Element | What it is | Declaration |
| --- | --- | --- |
| [`OperationalEntity`](#operationalentity) | An organization, team, external system or device represented in the operational model. | [API](../sysml-api/architecture/operational/structure/memo_operational.md#operationalentity) |
| [`OperationalParticipant`](#operationalparticipant) | The abstract base for people and non-human participants in a use case. | [API](../sysml-api/architecture/operational/context/actors/memo_actors.md#operationalparticipant) |
| [`User`](#user) | A person who uses the device, with their role, training and user characteristics. | [API](../sysml-api/architecture/operational/context/actors/memo_actors.md#user) |
| [`MemoActor`](#memoactor) | A non-human participant in a use case, such as another device or an external system. | [API](../sysml-api/architecture/operational/context/actors/memo_actors.md#memoactor) |

### Context and environment

| Element | What it is | Declaration |
| --- | --- | --- |
| [`UseContext`](#usecontext) | Where the device is used, which jurisdiction applies, and whether it connects to other systems. | [API](../sysml-api/architecture/operational/context/use_context/memo_use_context.md#usecontext) |
| [`UseEnvironment`](#useenvironment) | Physical conditions during use, such as lighting, noise, temperature and movement. | [API](../sysml-api/architecture/operational/context/use_context/memo_use_context.md#useenvironment) |

### Intended use and capabilities

| Element | What it is | Declaration |
| --- | --- | --- |
| [`IntendedUse`](#intendeduse) | What the device is intended to do, for which patients, and under what conditions. | [API](../sysml-api/architecture/operational/structure/memo_operational.md#intendeduse) |
| [`OperationalCapability`](#operationalcapability) | An ability the device or care team needs to provide, such as detecting a change in patient condition. | [API](../sysml-api/architecture/operational/structure/memo_operational.md#operationalcapability) |

### Calculations

| Element | What it is | Declaration |
| --- | --- | --- |
| [`ActivitiesOf`](#activitiesof) | Lists operational actions within a behavior. Stops at system functions. | [API](../sysml-api/architecture/operational/rollups/memo_rollups.md#activitiesof) |
| [`ActivityCost`](#activitycost) | Calculates an action's cost from duration, resource cost rates and per-use costs. | [API](../sysml-api/architecture/operational/rollups/memo_rollups.md#activitycost) |
| [`ScenarioCost`](#scenariocost) | Adds the costs of a scenario's actions. | [API](../sysml-api/architecture/operational/rollups/memo_rollups.md#scenariocost) |
| [`FinishTime`](#finishtime) | Calculates when an action finishes, using its duration and the finish times of preceding actions. | [API](../sysml-api/architecture/operational/rollups/memo_rollups.md#finishtime) |
| [`ScenarioDuration`](#scenarioduration) | Calculates how long a scenario takes, accounting for parallel actions. | [API](../sysml-api/architecture/operational/rollups/memo_rollups.md#scenarioduration) |
| [`ScenarioSuccess`](#scenariosuccess) | Calculates planned scenario success by multiplying its actions' success probabilities. | [API](../sysml-api/architecture/operational/rollups/memo_rollups.md#scenariosuccess) |
| [`ScenarioWeight`](#scenarioweight) | Returns one for a nominal scenario or the recorded likelihood for an alternate scenario. | [API](../sysml-api/architecture/operational/rollups/memo_rollups.md#scenarioweight) |
| [`ProcedureCost`](#procedurecost) | Adds weighted scenario costs and any per-procedure cost. | [API](../sysml-api/architecture/operational/rollups/memo_rollups.md#procedurecost) |
| [`ProcedureDuration`](#procedureduration) | Adds scenario durations multiplied by their scenario weights. | [API](../sysml-api/architecture/operational/rollups/memo_rollups.md#procedureduration) |
| [`HighDemandCount`](#highdemandcount) | Counts task assessments rated high or extreme. | [API](../sysml-api/architecture/operational/rollups/memo_rollups.md#highdemandcount) |
| [`HighestDemand`](#highestdemand) | Returns the highest difficulty rating in a set of task assessments. | [API](../sysml-api/architecture/operational/rollups/memo_rollups.md#highestdemand) |

### Architecture-description records

| Element | What it is | Declaration |
| --- | --- | --- |
| [`ArchitectureDescription`](#architecturedescription) | Records what an architecture description covers and who it is for. | [API](../sysml-api/architecture/operational/context/stakeholders/memo_stakeholders.md#architecturedescription) |
| [`ModelKind`](#modelkind) | Records the conventions used to build and interpret a type of model. | [API](../sysml-api/architecture/operational/context/stakeholders/memo_stakeholders.md#modelkind) |
| [`CorrespondenceRule`](#correspondencerule) | States what must agree between models or views. | [API](../sysml-api/architecture/operational/context/stakeholders/memo_stakeholders.md#correspondencerule) |

The [SysML reference](../sysml-api/index.md) also lists relationship definitions and enumeration values.
<!-- element-reference:end -->
