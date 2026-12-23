# Operational: complete example

The example describes a clinical use case, spot-check workflow, nominal and poor-signal paths, their participants and use conditions. A product-specific workflow refines the clinical work and connects device-performed activities to functions.

```sysml
package layer_operational {
    private import memo::*;
    private import ModelingMetadata::*;

    part def OximeterSystem specializes System;

    part careTeam : OperationalEntity {
        @MemoIdentity { :>> label = "Ward nursing team"; }
    }
    use case ucCheckOxygenation : ClinicalUseCase {
        @MemoIdentity { :>> providedId = "UC-1"; :>> label = "Check a patient's oxygenation"; }
        attribute :>> useCaseStatement = "Know whether the patient is adequately oxygenated.";
        subject :>> supportingSystem = careTeam;
        actor clinicianActor = clinician;
        ref :>> useContext = generalWard;
    }

    action def AttachProbe specializes ClinicalStep;
    action def ReadSaturation specializes ClinicalStep;
    action def RepositionProbe specializes ClinicalStep;

    part wfSpotCheck : ClinicalWorkflow {
        @MemoIdentity { :>> providedId = "WF-1"; :>> label = "Spot-check oxygenation"; }
        ref :>> useContext = generalWard;
        action scNominal : ClinicalScenario {
            @MemoIdentity { :>> label = "Reading obtained first time"; }
            action attach : AttachProbe;
            action read : ReadSaturation;
            first attach then read;
        }
        action scPoorSignal : ClinicalScenario {
            @MemoIdentity { :>> label = "Poor signal, probe repositioned"; }
            attribute :>> scenarioKind = ScenarioKind::alternate;
            action attach : AttachProbe;
            action reposition : RepositionProbe;
            action read : ReadSaturation;
            first attach then reposition;
            first reposition then read;
        }
    }
    connection : RealizesUseCase connect wfSpotCheck to ucCheckOxygenation;

    part clinician : User {
        @MemoIdentity { :>> label = "Ward clinician"; }
        attribute :>> userPopulation = "registered nurses on general wards";
        perform action attachFirstTime references wfSpotCheck.scNominal.attach;
        perform action readFirstTime references wfSpotCheck.scNominal.read;
    }
    requirement needTrustworthyReading : Need {
        @MemoIdentity { :>> providedId = "NEED-1"; :>> label = "Trustworthy oxygen reading"; }
        attribute :>> needKind = NeedKind::clinicalUser;
        doc /* A clinician needs an oxygen saturation reading they can act on. */
    }
    connection : HeldBy connect needTrustworthyReading to clinician;
    connection : Motivates connect needTrustworthyReading to ucCheckOxygenation;

    requirement intendedUse : IntendedUse {
        @MemoIdentity { :>> label = "Intended use"; }
        attribute :>> indication = "spot-check of functional oxygen saturation";
        attribute :>> patientPopulation = "adults on general wards";
    }
    part capSpotMeasurement : OperationalCapability {
        @MemoIdentity { :>> label = "Measure saturation at the bedside"; }
    }
    connection : RequiresCapability connect intendedUse to capSpotMeasurement;
    connection : EnablesUseCase connect capSpotMeasurement to ucCheckOxygenation;

    part generalWard : UseContext {
        @MemoIdentity { :>> label = "General ward"; }
        attribute :>> careSetting = "general hospital ward";
        attribute :>> connectedUse = false;
    }
    part wardEnvironment : UseEnvironment {
        @MemoIdentity { :>> label = "Ward bedside"; }
        attribute :>> lighting = "normal ward lighting, dimmed at night";
        attribute :>> noise = "moderate, frequent alarms nearby";
    }
    connection : SituatedIn connect generalWard to wardEnvironment;

    part tdaAttachProbe : TaskDifficultyAssessment {
        @MemoIdentity { :>> label = "Difficulty of attaching the probe"; }
        attribute :>> overallDifficulty = DemandLevelKind::low;
        attribute :>> dexterityDemand = DemandLevelKind::moderate;
        attribute :>> perceptualDemand = DemandLevelKind::low;
        ref :>> userPopulation = clinician;
        ref :>> useEnvironment = wardEnvironment;
    }
    connection : AssessesDifficulty connect tdaAttachProbe to wfSpotCheck.scNominal.attach;

    action fnMeasureSpO2 : SystemFunction {
        @MemoIdentity { :>> label = "Measure oxygen saturation"; }
    }
    part oximeter : OximeterSystem {
        @MemoIdentity { :>> label = "Pulse oximeter"; }
        perform wfWithOximeter.scNominal.read;
    }
    allocate fnMeasureSpO2 to oximeter;
    use case ucCheckWithOximeter : OperationalUseCase {
        @MemoIdentity { :>> providedId = "UC-2"; :>> label = "Check oxygenation with the oximeter"; }
        subject :>> supportingSystem = oximeter;
        actor clinicianActor = clinician;
    }
    part wfWithOximeter : OperationalWorkflow {
        @MemoIdentity { :>> providedId = "WF-2"; :>> label = "Spot-check with the oximeter"; }
        action scNominal : OperativeScenario {
            action attach : OperativeAction {
                @MemoIdentity { :>> label = "Attach the probe"; }
                attribute :>> expectedDuration = 10 [s];
            }
            action read : OperativeAction {
                @MemoIdentity { :>> label = "Read the saturation"; }
                attribute :>> expectedDuration = 15 [s];
                perform fnMeasureSpO2;
            }
            first attach then read;
        }
    }
    connection : RealizesUseCase connect wfWithOximeter to ucCheckWithOximeter;
    #refinement dependency wfWithOximeter::scNominal::attach to wfSpotCheck::scNominal::attach;
    #refinement dependency wfWithOximeter::scNominal::read to wfSpotCheck::scNominal::read;
}
```

[Return to the layer](../../../ontology/operational.md).
