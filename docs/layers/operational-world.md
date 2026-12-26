# GPCA workflows and scenarios

!!! abstract "Running example"

    The **GPCA infusion pump**, continued from
    [Use cases](use-cases.md).

## Scope

*How is the use case pursued, and what paths can the work take?*

The use case established what to achieve: deliver patient-controlled analgesia within
prescribed limits. It did not describe the work required to achieve it
or what happens when conditions depart from the nominal path.

This chapter describes those paths without assigning responsibility to
software, hardware, or mechanics yet.

## Use case, workflow, scenario

The model uses separate elements for the use case, analysis of work and individual paths:

| Element | What it is | IEC 62366-1 |
| --- | --- | --- |
| **Use case** | What the user wants to achieve. | — |
| **Workflow** | The analysis of one body of work that pursues the use case: who does it, where, with what equipment, what starts it, what holds before and after it, what comes out, and what is needed and not yet met. It holds no steps. | The use specification (5.1) for that body of work, drawing on the user interface characteristics related to safety (5.2) and the known use-related hazards (5.3). |
| **Scenario** | The stepwise actions that complete the workflow. The nominal scenario starts and ends where the workflow does; an alternate states what differs for it, such as why the user leaves the nominal path. | The use scenario: a sequence of tasks by a user in a use environment, and the device's responses. |

The standard has no "workflow"; MEMO's workflow is the use specification scoped to one body of work.

## Two levels

A use case and a workflow are each declared at a level by their type, and the level decides what
they may say. `UseCase` and `Workflow` are abstract: a project states which level each
one is at.

| | Level 1: Clinical Procedures | Level 2: black box |
| --- | --- | --- |
| Question | What must happen to the patient? | Who and what does it, with what, how long, at what cost? |
| Use case and workflow | `ClinicalUseCase` or, with the Clinical extension, `ClinicalProcedure`; `ClinicalWorkflow` | `OperationalUseCase`, `OperationalWorkflow` |
| Scenario and step | `ClinicalScenario`, `ClinicalStep` | `OperativeScenario`, `OperativeAction` |
| Subject | An `OperationalEntity`: the care team, the setting | A `System` or `SystemOfSystems`: one variant of a platform |
| Names a product? | Never | Yes, the variant's |
| Numbers | None | Time, cost, success and likelihood, per variant |
| Varies by | Clinical technique only | Platform: current, ours, a competitor's |

The type and the subject must agree (`CR-ONT-093`), and a workflow realizes a use case of its own
level (`CR-ONT-103`). A scenario and a step are at the level of the workflow that holds them, and say so by
their type (`CR-ONT-139`).

The levels join at the step, and nowhere else:

- A clinical procedure has a clinical workflow, the workflow has clinical scenarios, and a scenario has
  clinical steps.
- A clinical step where a system takes part has an operational workflow. The workflow has operative
  scenarios, and a scenario has operative actions. A clinical step without one is complete.
- An operative action that the system performs has a functional flow. The flow has functional scenarios,
  and a scenario has functional steps, each performed by a function.


Level 1 defines the shared structure for comparison.
A level-1 step can name the generic instruments it uses and state its typical time and difficulty.
On a laparoscopic tower and a robot, the same step can have different durations, instruments and success rates. The planned values of a variant,
and every success rate, likelihood and cost, belong to its level 2, and only those are rolled up. A level-2 activity uses upward `#refinement` to name the level-1 step it carries out.
The level-1 use case provides the shared baseline for comparing variants.

A product-specific activity records its performer, resources and estimates:

- Native `perform` identifies the performer.
- The activity definition states the work.
- `instruments` names the resources used; each one is a `Uses` link.
- `targets` names what the activity acts on.
- `expectedDuration` records planned duration, and `expectedDifficulty` how demanding the step is.
- `plannedSuccessProbability` records planned success probability. A `MemoResource` records the cost of an hour of capacity and the cost of one use.
Staff are resources because `User` specializes `MemoResource`.
The platform can also be a resource. Money is a quantity, in the one currency a project
declares. Roll-up calculations derive scenario and procedure time, cost and success.
Authors do not enter those totals.
A `TradeStudy` compares the resulting values across variants.

Current, proposed and competitor are `variant`s, not a state on the workflow.

## From one use case to several workflows

A use case can be supported by more than one workflow. The GPCA model separates
the therapy into three bodies of work:

| Workflow | Entry | Completion |
| --- | --- | --- |
| `wfPrepareAndStartTherapy` | A valid prescription and prepared reservoir are available | Therapy starts with confirmed prescription limits |
| `wfManageActiveTherapy` | Basal therapy is active | A bolus is handled or therapy continues safely |
| `wfRespondToTherapyAlarm` | An alarm or degraded condition is detected | The pump is safe and the clinician has resolved or escalated the condition |

The separation matters. Preparing therapy, managing active delivery, and
responding to an alarm have different actors, preconditions, and success
criteria. Combining them into one large flow would hide those boundaries.

Each workflow is a `Workflow` part. The analysis is modeled through references and owned elements.
`UseContext` and `UseEnvironment` references identify the setting.
The workflow owns its `WorkflowResource` equipment parts.
A `Need` names the workflow, or the step, it arises in (`arisesIn`) and sets `metByCurrentPractice` to false when current practice does not meet it. The users are whoever performs its scenarios' steps.

## A scenario is the steps

A workflow analyses the work. A **scenario** is that work done, step by step,
between the start and the end the workflow states. An **occurrence** is one actual execution of a
scenario.

[![Scenario-driven operational modeling](../assets/scenario-driven-modeling.png)](../assets/scenario-driven-modeling.png){ .memo-zoomable aria-label="Open the scenario-driven modeling diagram" }

The GPCA model has six scenarios:

| Scenario | Kind | What changes the path |
| --- | --- | --- |
| `osNominalTherapy` | Nominal | Therapy completes within configured limits |
| `osLockoutBolus` | Alternate | The patient requests a bolus while lockout is active |
| `osOcclusionAlarm` | Exception | A downstream occlusion is detected |
| `osAirInLine` | Exception | Air is detected in the tubing |
| `osEmptyReservoir` | Exception | The reservoir reaches its empty threshold |
| `osPowerLoss` | Recovery | Mains power is lost and therapy transfers or recovers safely |

Each is nested in its workflow and holds its own steps. One that leaves the nominal path
also records what triggers it, the state it applies in and how it ends. A step that occurs in several scenarios is
one action definition used in each, never a copy.

## The lockout path

`osLockoutBolus` makes the safety situation concrete:

1. Basal infusion is active and the lockout interval is running.
2. The patient presses the bolus button.
3. The pump checks the lockout state.
4. The request is rejected and logged.
5. Basal delivery continues without additional drug.

The scenario is the shared situation that later requirements, hazards,
controls, functions, and verification cases refer to. Without it, “prevent
overdose” remains a statement detached from the user action and device state
that create the risk.

## Links to the next chapter

Functional analysis takes each selected scenario and asks what the system must
do on that path. For the lockout scenario, it must at least:

- accept the bolus request;
- determine whether lockout is active;
- prevent additional delivery when the request is ineligible;
- preserve basal therapy; and
- record the rejected request.

Those are system responsibilities, not implementation decisions. The next
layer turns them into functions and functional flows before any component is
chosen.

[Next: Functional Analysis](operations-system.md)
