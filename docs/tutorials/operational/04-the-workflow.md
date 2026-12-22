# Lesson 4 · The workflow

[Series overview](index.md) · Previous: [The steps](03-the-steps.md) · Next: [The nominal scenario](05-the-nominal-scenario.md)

## The idea

A workflow is the analysis of one body of work toward the use case: where it starts
and ends, in which context, with what equipment. It is IEC 62366-1's use
specification scoped to one piece of work. Its paths, the scenarios, come in
the next two lessons.

A workflow is a **part** that contains alternative scenario descriptions. Each scenario is an action with its own ordered steps. Containment within the workflow does not specify an execution order between those scenarios.

## Write it

After the step definitions:

```sysml
part wfSpotCheck : ClinicalWorkflow {
    @MemoIdentity { :>> providedId = "WF-1"; :>> label = "Spot-check oxygenation"; }
    attribute :>> preCondition = "patient at rest, probe at hand";
    attribute :>> postCondition = "saturation recorded";
    ref :>> useContext = generalWard;
}
connection : RealizesUseCase connect wfSpotCheck to ucCheckOxygenation;
```

## Line by line


```sysml
part wfSpotCheck : ClinicalWorkflow {
```

- **Notation.** A part usage.
- **What it says.** There is a clinical workflow, the spot check.
- **Why.** `ClinicalWorkflow` is the level-1 workflow, and it must realize a level-1 use case (CR-ONT-103 reports a clinical workflow that realizes an operational use case). A part because its scenarios are alternatives, as the idea above explains.

```sysml
@MemoIdentity { :>> providedId = "WF-1"; :>> label = "Spot-check oxygenation"; }
```

- [Identity notation](../hardware/00-reading-the-notation.md).
- **What it says.** Its engineering id and the name people read.

```sysml
attribute :>> preCondition = "patient at rest, probe at hand";
attribute :>> postCondition = "saturation recorded";
```

- **Notation.** Two text values.
- **What it says.** What must hold before the work, and what holds after it.
- **Why.** They are the workflow's, not a scenario's: every path through the work starts from the same place, so they are stated once. `trigger` (what starts the work) and `expectedResult` (what comes out of it) belong here too; this workflow leaves the trigger to its use case.

```sysml
ref :>> useContext = generalWard;
```

- **Notation.** A reference, as in lesson 2.
- **What it says.** The work happens in the general ward.

```sysml
}
```

- **Notation.** Closes the workflow, for now: lessons 5 and 6 add its scenarios inside it.

```sysml
connection : RealizesUseCase connect wfSpotCheck to ucCheckOxygenation;
```

- **Notation.** A typed connection.
- **What it says.** The spot-check workflow realizes the oxygenation use case.
- **Why.** Workflow first, use case second. The link points from the workflow to the use case.
Several workflows, such as spot checking and continuous monitoring, can realize one use case.
The use case does not own them.

## Good to know

Equipment the work needs (a probe, a chart) is a `WorkflowResource` part inside
the workflow. People use `User`, which also specializes `MemoResource`. Native `perform` identifies who carries out each step (lesson 7).

## The operational file so far

```sysml
package pulse_oximeter_use {
    private import memo::*;
    private import pulse_oximeter::*;

    part wardTeam : OperationalEntity {
        @MemoIdentity { :>> providedId = "OE-1"; :>> label = "Ward nursing team"; }
    }
    part generalWard : UseContext {
        @MemoIdentity { :>> providedId = "CTX-1"; :>> label = "General ward"; }
        attribute :>> careSetting = "general hospital ward";
        attribute :>> environment = "bedside, normal ward lighting";
        attribute :>> connectedUse = false;
    }

    use case ucCheckOxygenation : ClinicalUseCase {
        @MemoIdentity { :>> providedId = "UC-1"; :>> label = "Check a patient's oxygenation"; }
        attribute :>> useCaseKind = UseCaseKind::care;
        attribute :>> goalStatement = "Know whether the patient is adequately oxygenated.";
        attribute :>> trigger = "routine observation round, or the patient looks unwell";
        attribute :>> successOutcome = "a trustworthy saturation value is recorded";
        attribute :>> failureOutcome = "no reliable value, so the clinician escalates";
        subject :>> supportingSystem = wardTeam;
        actor clinicianActor = clinician;
        ref :>> useContext = generalWard;
    }
    connection : Motivates connect needTrustworthyReading to ucCheckOxygenation;

    action def AttachProbe specializes OperativeAction {
        @MemoIdentity { :>> label = "Attach the probe"; }
        doc /* Place the probe on a finger with good perfusion. */
    }
    action def ReadSaturation specializes OperativeAction {
        @MemoIdentity { :>> label = "Read the saturation"; }
        doc /* Wait for a stable value and read it. */
    }
    action def RecordReading specializes OperativeAction {
        @MemoIdentity { :>> label = "Record the reading"; }
    }
    action def RepositionProbe specializes OperativeAction {
        @MemoIdentity { :>> label = "Reposition the probe"; }
        doc /* Move the probe to another finger, warm the hand if it is cold. */
    }

    part wfSpotCheck : ClinicalWorkflow {
        @MemoIdentity { :>> providedId = "WF-1"; :>> label = "Spot-check oxygenation"; }
        attribute :>> preCondition = "patient at rest, probe at hand";
        attribute :>> postCondition = "saturation recorded";
        ref :>> useContext = generalWard;
    }
    connection : RealizesUseCase connect wfSpotCheck to ucCheckOxygenation;
}
```

Next: [Lesson 5 · The nominal scenario](05-the-nominal-scenario.md)
