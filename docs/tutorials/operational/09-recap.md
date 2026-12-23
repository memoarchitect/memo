# Lesson 9 · Recap: the use, end to end

[Series overview](index.md) · Previous: [Level 2: with the oximeter](08-level-two.md)

## The idea

The operational model answers these questions for the spot check:

- Who performs it? The clinician acts for the ward team.
- What is the use case? Learn the patient's oxygenation.
- Where does it occur? In the general ward.
- Which path applies? The first attempt, or another attempt after the clinician repositions the probe.
- With the oximeter, how long does each step take?
- Which device function performs the reading step?

## The chain

| From | Relation | To |
|---|---|---|
| need (hardware series) | `Motivates` | clinical use case |
| clinical workflow | `RealizesUseCase` | clinical use case |
| clinical workflow | states | what holds before and after the work |
| clinical workflow | owns | nominal and alternate scenarios |
| scenario | owns, ordered by `first … then` | step usages, typed by step definitions |
| clinician | `perform action … references` | each step usage |
| operational workflow | `RealizesUseCase` | operational use case, subject the oximeter |
| level-2 activity | `#refinement` | the level-1 step |
| level-2 activity | `perform` | `fnMeasureSpO2`, the function |
| oximeter | `perform` | the level-2 reading activity |

## Rules that check it

Each of these was triggered deliberately on a copy of this model to confirm the
validator reports it:

| Mistake | Rule |
|---|---|
| clinical use case whose subject is the system | CR-ONT-093 |
| `plannedSuccessProbability` on a level-1 step | CR-ONT-094 |
| system-performed activity that performs no function | CR-ONT-096 |
| function performed from a level-1 step | CR-ONT-097 |
| `likelihood` on a level-1 scenario | CR-ONT-099 |
| step owned by the workflow instead of a scenario | CR-ONT-102 |
| clinical workflow realizing an operational use case | CR-ONT-103 |
| precondition or postcondition on the nominal scenario instead of the workflow | CR-ONT-138 |

## Where to go next

[Model the functions, step by step](../functional-flow/index.md) takes the
function the reading activity performs and shows what flows between its parts.

## The finished operational file

```sysml
package pulse_oximeter_use {
    private import memo::*;
    private import pulse_oximeter::*;
    private import ModelingMetadata::*;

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
        attribute :>> useCaseStatement = "Know whether the patient is adequately oxygenated.";
        attribute :>> trigger = "routine observation round, or the patient looks unwell";
        attribute :>> successOutcome = "a trustworthy saturation value is recorded";
        attribute :>> failureOutcome = "no reliable value, so the clinician escalates";
        subject :>> supportingSystem = wardTeam;
        actor clinicianActor = clinician;
        ref :>> useContext = generalWard;
    }
    connection : Motivates connect needTrustworthyReading to ucCheckOxygenation;

    action def AttachProbe specializes ClinicalStep {
        @MemoIdentity { :>> label = "Attach the probe"; }
        doc /* Place the probe on a finger with good perfusion. */
    }
    action def ReadSaturation specializes ClinicalStep {
        @MemoIdentity { :>> label = "Read the saturation"; }
        doc /* Wait for a stable value and read it. */
    }
    action def RecordReading specializes ClinicalStep {
        @MemoIdentity { :>> label = "Record the reading"; }
    }
    action def RepositionProbe specializes ClinicalStep {
        @MemoIdentity { :>> label = "Reposition the probe"; }
        doc /* Move the probe to another finger, warm the hand if it is cold. */
    }

    part wfSpotCheck : ClinicalWorkflow {
        @MemoIdentity { :>> providedId = "WF-1"; :>> label = "Spot-check oxygenation"; }
        attribute :>> preCondition = "patient at rest, probe at hand";
        attribute :>> postCondition = "saturation recorded";
        ref :>> useContext = generalWard;

        action scNominal : ClinicalScenario {
            @MemoIdentity { :>> providedId = "SC-1"; :>> label = "Reading obtained first time"; }
            action attach : AttachProbe;
            action read : ReadSaturation;
            action record : RecordReading;
            first attach then read;
            first read then record;
        }

        action scPoorSignal : ClinicalScenario {
            @MemoIdentity { :>> providedId = "SC-2"; :>> label = "Poor signal, probe repositioned"; }
            attribute :>> scenarioKind = ScenarioKind::alternate;
            attribute :>> trigger = "the oximeter shows poor signal";
            attribute :>> postCondition = "saturation recorded after repositioning";
            action attach : AttachProbe;
            action reposition : RepositionProbe;
            action read : ReadSaturation;
            action record : RecordReading;
            first attach then reposition;
            first reposition then read;
            first read then record;
        }
    }
    connection : RealizesUseCase connect wfSpotCheck to ucCheckOxygenation;

    part oximeterSystem : PulseOximeterSystem {
        @MemoIdentity { :>> label = "Pulse oximeter, as used"; }
        perform wfSpotCheckOximeter.scNominal.read;
    }
    use case ucSpotCheckWithOximeter : OperationalUseCase {
        @MemoIdentity { :>> providedId = "UC-2"; :>> label = "Spot-check SpO2 with the oximeter"; }
        attribute :>> useCaseKind = UseCaseKind::care;
        subject :>> supportingSystem = oximeterSystem;
        actor clinicianActor = clinician;
    }
    part wfSpotCheckOximeter : OperationalWorkflow {
        @MemoIdentity { :>> providedId = "WF-2"; :>> label = "Spot-check with the oximeter"; }
        action scNominal : OperativeScenario {
            @MemoIdentity { :>> label = "Reading obtained first time, with the oximeter"; }
            action attach : OperativeAction {
                @MemoIdentity { :>> label = "Attach the probe"; }
                attribute :>> expectedDuration = 10 [s];
            }
            action read : OperativeAction {
                @MemoIdentity { :>> label = "Read the saturation"; }
                attribute :>> expectedDuration = 15 [s];
                perform fnMeasureSpO2;
            }
            action record : OperativeAction {
                @MemoIdentity { :>> label = "Record the reading"; }
                attribute :>> expectedDuration = 20 [s];
            }
            first attach then read;
            first read then record;
        }
    }
    connection : RealizesUseCase connect wfSpotCheckOximeter to ucSpotCheckWithOximeter;
    #refinement dependency wfSpotCheckOximeter::scNominal::attach to wfSpotCheck::scNominal::attach;
    #refinement dependency wfSpotCheckOximeter::scNominal::read to wfSpotCheck::scNominal::read;
    #refinement dependency wfSpotCheckOximeter::scNominal::record to wfSpotCheck::scNominal::record;
}
```
