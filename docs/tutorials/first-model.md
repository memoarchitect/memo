# Tutorial: model a temperature alarm

This tutorial builds a model of a bedside alarm that detects a high temperature and alerts a clinician. It starts with the clinical need, adds the required behavior and design, and defines a verification case for the alarm. The temperatures and timing values are illustrative design values for this example.

MEMO must already be available in your SysML project. Use the [installation guide](../how-to/install/index.md) if the library import does not resolve.

Create `temperature_alarm.sysml`. Start with section 1, then add each subsequent snippet above the package's final `}`. The complete file appears at the end. The sections also explain the rule findings expected as the model develops.

<a id="what-you-will-build"></a>
<a id="the-use-case-you-are-modeling"></a>
<a id="modeling-route"></a>

## Model scope

The clinician needs to observe the patient's temperature and respond to a high reading. The device contributes two functions: evaluate the reading and notify the clinician. The model assigns those functions to a logical alarm channel, relates that channel to software and hardware, and records the relevant requirement and risk control.

The diagram shows the elements and relationships developed in the tutorial:

```mermaid
flowchart LR
  need["maintainSafePatientTemperature<br/><small>Need</small>"]
  uc["keepTemperatureSafe<br/><small>ClinicalUseCase</small>"]
  wf["temperatureCare<br/><small>ClinicalWorkflow</small>"]
  req["alarmAboveLimit<br/><small>Requirement</small>"]
  fn["evaluateTemperature<br/><small>SystemFunction</small>"]
  lc["alarmChannel<br/><small>LogicalComponent</small>"]
  sw["evaluationModule<br/><small>SoftwareModule</small>"]
  hz["missedHighTemperature<br/><small>Hazard</small>"]
  rc["independentAlarmCheck<br/><small>RiskControlMeasure</small>"]
  vc["highTemperatureAlarmTest<br/><small>VerificationCase</small>"]
  need -->|Motivates| uc
  wf -->|RealizesUseCase| uc
  need -->|DerivesFrom| req
  hz -->|DerivesFrom| req
  req -->|satisfy … by| fn
  fn -->|allocate| lc
  lc -->|RealizedBy| sw
  rc -->|Mitigates| hz
  rc -->|ControlImplementedBy| sw
  vc -->|subject| fn
  vc -->|subject| rc
```

## 1. Clinical need

Create `temperature_alarm.sysml` with this content.

```sysml
// temperature_alarm.sysml
package temperature_alarm {
    private import memo::*;

    part def TemperatureAlarm specializes System {
        attribute :>> systemBoundaryDescription = "A bedside temperature alarm: the probe, the firmware, and the audible alert.";
    }

    part clinician : User {
        attribute :>> actorKind = ActorKind::clinician;
    }
    requirement maintainSafePatientTemperature : Need {
        attribute :>> needKind = NeedKind::clinicalUser;
        doc /* The clinician needs to keep the patient's temperature within a safe range. */
    }
    connection : HeldBy connect maintainSafePatientTemperature to clinician;
}
```

`TemperatureAlarm` defines the system boundary. `clinician` represents its user, and `maintainSafePatientTemperature` records the clinical need. `HeldBy` connects that need to the clinician.

The example uses native names for references and display. Add `MemoIdentity` metadata if your process also assigns engineering identifiers or display labels.

`memo validate` reports nothing at this point.

## 2. Use case, workflow and scenario

Add this snippet above the closing `}`.

```sysml
    use case keepTemperatureSafe : ClinicalUseCase {
        attribute :>> useCaseKind = UseCaseKind::care;
        attribute :>> goalStatement = "Keep the monitored patient's temperature within a safe range.";
        subject supportingSystem;
        actor clinicianActor = clinician;
    }
    connection : Motivates connect maintainSafePatientTemperature to keepTemperatureSafe;

    action monitorTemperatureStatus : OperativeAction;
    action respondToTemperatureAlert : OperativeAction;
    part temperatureCare : ClinicalWorkflow {
        action highTemperatureScenario : OperativeScenario {
            attribute :>> scenarioKind = ScenarioKind::nominal;
            attribute :>> pathSummary = "The clinician observes status and responds to a high-temperature alert.";
            perform monitorTemperatureStatus;
            perform respondToTemperatureAlert;
            first monitorTemperatureStatus then respondToTemperatureAlert;
        }
    }
    connection : RealizesUseCase connect temperatureCare to keepTemperatureSafe;
```

The use case identifies the clinician's goal and names the clinician as its actor. The workflow groups the work supporting that goal. Its scenario orders two clinical actions: observe the temperature and respond to the alert. `RealizesUseCase` links the workflow to the use case, while `Motivates` identifies the need that led to the goal.

`memo validate` reports no new findings at this stage.

## 3. Functions

Add this snippet above the closing `}`. It declares the two device functions and their order in the alarm route.

```sysml
    action evaluateTemperature : SystemFunction;
    action notifyClinician : SystemFunction;
    action alarmChain : FunctionalFlow {
        action evaluate :> evaluateTemperature;
        action notify :> notifyClinician;
        first evaluate then notify;
    }
```

The functions are actions because they describe behavior. `alarmChain` reuses each function at a named position through subsetting (`:>`), and `first … then` orders those positions. Hardware and software are introduced separately in section 5.

`memo validate` now warns twice with **CR-MED-022**: neither function is
allocated to anything that carries it out yet. Section 5 does that.

## 4. Requirement

The alarm requirement must specify the triggering condition, response and allowed delay. This example uses an event-driven EARS statement: when the measured temperature exceeds the threshold, the alarm must issue an audible alert within two seconds. Add the following snippet above the closing `}`.

```sysml
    requirement alarmAboveLimit : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        doc /* When the measured temperature exceeds 38.0 °C, the temperature alarm shall issue an audible alert within 2 seconds. */
        attribute :>> notation = RequirementNotationKind::ears;
        attribute :>> earsPattern = EarsPatternKind::eventDriven;
        attribute :>> obligation = ObligationKind::shall;
        attribute :>> conditionClause = "When the measured temperature exceeds 38.0 °C";
        attribute :>> systemResponse = "issue an audible alert within 2 seconds";
        attribute :>> acceptanceCriteria = "At 38.1 °C, an audible alert begins within 2 seconds.";
    }
    connection : DerivesFrom connect maintainSafePatientTemperature to alarmAboveLimit;
    satisfy alarmAboveLimit by evaluateTemperature;
```

Native `doc` contains the requirement text. The authoring attributes record its EARS fields. `DerivesFrom` identifies the source need, and `satisfy` identifies the evaluation function intended to meet it.

The acceptance criterion uses the same threshold and delay as the statement. An actual test procedure would also need to define how the input is applied and how the alert's start is measured. The sentence pattern alone does not settle those details.

`memo validate` still reports the two CR-MED-022 warnings from section 3.

## 5. Architecture and risk

Add this snippet above the closing `}`. It allocates the functions, identifies their implementation and adds the missed-alert risk analysis.

```sysml
    part alarmChannel : LogicalComponent {
        attribute :>> responsibility = "Decide when the temperature is out of range and raise the alert";
    }
    allocate evaluateTemperature to alarmChannel;
    allocate notifyClinician to alarmChannel;

    part alarmFirmware : SoftwareSystem {
        attribute :>> safetyClass = SafetyClassKind::B;
        part evaluationModule : SoftwareModule {
            attribute :>> moduleKind = ModuleKind::unit;
            attribute :>> safetyClass = SafetyClassKind::B;
            attribute :>> responsibility = "Compare the measured temperature with the limit";
        }
    }
    part sensorProbe : HardwareAssembly {
        attribute :>> responsibility = "Measure the patient's temperature";
        part thermistor : Sensor {
            attribute :>> measurand = "Skin temperature";
            attribute :>> patientContact = true;
            attribute :>> contactNature = "Intact skin";
            attribute :>> contactDuration = "Prolonged, up to 30 days";
        }
    }
    allocation : RealizedBy allocate alarmChannel to alarmFirmware.evaluationModule;
    allocation : RealizedBy allocate alarmChannel to sensorProbe;
    satisfy alarmAboveLimit by alarmFirmware.evaluationModule;

    item missedHighTemperature : Hazard {
        attribute :>> hazardType = HazardTypeKind::informationError;
        attribute :>> severity = SeverityKind::serious;
    }
    part independentAlarmCheck : RiskControlMeasure {
        attribute :>> controlKind = RiskControlKind::alarm;
        attribute :>> implementationKind = RiskControlImplementationKind::softwareDesign;
    }
    connection : Mitigates connect independentAlarmCheck to missedHighTemperature {
        attribute :>> mitigationKind = MitigationKind::hazard;
    }
    connection : ControlImplementedBy connect independentAlarmCheck to alarmFirmware.evaluationModule;

    item feverUnnoticed : HazardousSituation {
        attribute :>> exposedPersons = "patient";
        attribute :>> operatingCondition = "The patient's temperature is above the limit and no alert sounds.";
    }
    connection : TracesRisk connect missedHighTemperature to feverUnnoticed;
    item heatInjury : Harm {
        attribute :>> clinicalImpact = "Untreated fever or hyperthermia that needs clinical intervention.";
    }
    connection : LeadsToHarm connect feverUnnoticed to heatInjury;
    connection : DerivesFrom connect missedHighTemperature to alarmAboveLimit;
```

Native allocation assigns the functions to `alarmChannel`. `RealizedBy` relates the channel to the firmware module and probe. The module's software safety class and the probe's patient-contact fields describe different implementation concerns.

The risk analysis records a missed high-temperature indication, the resulting exposure situation and possible harm. `independentAlarmCheck` is the proposed control. `Mitigates` identifies its hazard, and `ControlImplementedBy` identifies the implementing module. The hazard also drives the alarm requirement through `DerivesFrom`.

The CR-MED-022 warnings are gone. `memo validate` now reports **CR-MED-003**:
the risk control has not been verified yet, which ISO 14971 clause 7.2
requires. Section 6 adds the test. It also warns **CR-MED-006**, which stays:
see the note after the complete file.

## 6. Verification

Add this snippet above the closing `}`.

```sysml
    verification highTemperatureAlarmTest : VerificationCase {
        attribute :>> methodKind = MemoVerificationMethodKind::test;
        attribute :>> acceptanceCriteria = "With a simulated temperature of 38.1 °C, an audible alert starts within 2 seconds.";
        subject verified : Base::Anything[*] = (evaluateTemperature, independentAlarmCheck);
        objective { verify alarmAboveLimit; }
    }
    part alarmTestReport : MemoEvidence {
        attribute :>> evidenceKind = EvidenceKind::testArtifact;
        attribute :>> evidenceType = "test report";
    }
    connection : ProducesEvidence connect highTemperatureAlarmTest to alarmTestReport;
```

The verification case names the evaluation function and control as its subjects. Its objective identifies the requirement, and its acceptance criterion specifies the expected response. `ProducesEvidence` connects the case to its evidence record. The record still needs the observations and configuration from the assessment it documents.

CR-MED-003 is gone.

## Complete file

Your finished `temperature_alarm.sysml`:

```sysml
// temperature_alarm.sysml
package temperature_alarm {
    private import memo::*;

    part def TemperatureAlarm specializes System {
        attribute :>> systemBoundaryDescription = "A bedside temperature alarm: the probe, the firmware, and the audible alert.";
    }

    part clinician : User {
        attribute :>> actorKind = ActorKind::clinician;
    }
    requirement maintainSafePatientTemperature : Need {
        attribute :>> needKind = NeedKind::clinicalUser;
        doc /* The clinician needs to keep the patient's temperature within a safe range. */
    }
    connection : HeldBy connect maintainSafePatientTemperature to clinician;

    use case keepTemperatureSafe : ClinicalUseCase {
        attribute :>> useCaseKind = UseCaseKind::care;
        attribute :>> goalStatement = "Keep the monitored patient's temperature within a safe range.";
        subject supportingSystem;
        actor clinicianActor = clinician;
    }
    connection : Motivates connect maintainSafePatientTemperature to keepTemperatureSafe;

    action monitorTemperatureStatus : OperativeAction;
    action respondToTemperatureAlert : OperativeAction;
    part temperatureCare : ClinicalWorkflow {
        action highTemperatureScenario : OperativeScenario {
            attribute :>> scenarioKind = ScenarioKind::nominal;
            attribute :>> pathSummary = "The clinician observes status and responds to a high-temperature alert.";
            perform monitorTemperatureStatus;
            perform respondToTemperatureAlert;
            first monitorTemperatureStatus then respondToTemperatureAlert;
        }
    }
    connection : RealizesUseCase connect temperatureCare to keepTemperatureSafe;

    action evaluateTemperature : SystemFunction;
    action notifyClinician : SystemFunction;
    action alarmChain : FunctionalFlow {
        action evaluate :> evaluateTemperature;
        action notify :> notifyClinician;
        first evaluate then notify;
    }

    requirement alarmAboveLimit : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        doc /* When the measured temperature exceeds 38.0 °C, the temperature alarm shall issue an audible alert within 2 seconds. */
        attribute :>> notation = RequirementNotationKind::ears;
        attribute :>> earsPattern = EarsPatternKind::eventDriven;
        attribute :>> obligation = ObligationKind::shall;
        attribute :>> conditionClause = "When the measured temperature exceeds 38.0 °C";
        attribute :>> systemResponse = "issue an audible alert within 2 seconds";
        attribute :>> acceptanceCriteria = "At 38.1 °C, an audible alert begins within 2 seconds.";
    }
    connection : DerivesFrom connect maintainSafePatientTemperature to alarmAboveLimit;
    satisfy alarmAboveLimit by evaluateTemperature;

    part alarmChannel : LogicalComponent {
        attribute :>> responsibility = "Decide when the temperature is out of range and raise the alert";
    }
    allocate evaluateTemperature to alarmChannel;
    allocate notifyClinician to alarmChannel;

    part alarmFirmware : SoftwareSystem {
        attribute :>> safetyClass = SafetyClassKind::B;
        part evaluationModule : SoftwareModule {
            attribute :>> moduleKind = ModuleKind::unit;
            attribute :>> safetyClass = SafetyClassKind::B;
            attribute :>> responsibility = "Compare the measured temperature with the limit";
        }
    }
    part sensorProbe : HardwareAssembly {
        attribute :>> responsibility = "Measure the patient's temperature";
        part thermistor : Sensor {
            attribute :>> measurand = "Skin temperature";
            attribute :>> patientContact = true;
            attribute :>> contactNature = "Intact skin";
            attribute :>> contactDuration = "Prolonged, up to 30 days";
        }
    }
    allocation : RealizedBy allocate alarmChannel to alarmFirmware.evaluationModule;
    allocation : RealizedBy allocate alarmChannel to sensorProbe;
    satisfy alarmAboveLimit by alarmFirmware.evaluationModule;

    item missedHighTemperature : Hazard {
        attribute :>> hazardType = HazardTypeKind::informationError;
        attribute :>> severity = SeverityKind::serious;
    }
    part independentAlarmCheck : RiskControlMeasure {
        attribute :>> controlKind = RiskControlKind::alarm;
        attribute :>> implementationKind = RiskControlImplementationKind::softwareDesign;
    }
    connection : Mitigates connect independentAlarmCheck to missedHighTemperature {
        attribute :>> mitigationKind = MitigationKind::hazard;
    }
    connection : ControlImplementedBy connect independentAlarmCheck to alarmFirmware.evaluationModule;

    item feverUnnoticed : HazardousSituation {
        attribute :>> exposedPersons = "patient";
        attribute :>> operatingCondition = "The patient's temperature is above the limit and no alert sounds.";
    }
    connection : TracesRisk connect missedHighTemperature to feverUnnoticed;
    item heatInjury : Harm {
        attribute :>> clinicalImpact = "Untreated fever or hyperthermia that needs clinical intervention.";
    }
    connection : LeadsToHarm connect feverUnnoticed to heatInjury;
    connection : DerivesFrom connect missedHighTemperature to alarmAboveLimit;

    verification highTemperatureAlarmTest : VerificationCase {
        attribute :>> methodKind = MemoVerificationMethodKind::test;
        attribute :>> acceptanceCriteria = "With a simulated temperature of 38.1 °C, an audible alert starts within 2 seconds.";
        subject verified : Base::Anything[*] = (evaluateTemperature, independentAlarmCheck);
        objective { verify alarmAboveLimit; }
    }
    part alarmTestReport : MemoEvidence {
        attribute :>> evidenceKind = EvidenceKind::testArtifact;
        attribute :>> evidenceType = "test report";
    }
    connection : ProducesEvidence connect highTemperatureAlarmTest to alarmTestReport;
}
```

`memo validate` reports one warning on this file, **CR-MED-006**: "a hazardous
situation is described by the harm it can cause". The model does link the
situation to its harm, with `LeadsToHarm`, the relationship MEMO declares for
exactly that pair. The rule reads only `TracesRisk` today, so it does not see
the link. That is a known MEMO issue; writing `TracesRisk` there instead would
silence the warning.

Use your editor's reference navigation to follow these paths:

1. Follow the need to its requirement.
2. Follow the requirement to the function that satisfies it.
3. Follow the function to its responsible component.
4. Follow the hazard to the test that checks its control.

Continue with the [hardware](hardware/index.md), [operational](operational/index.md) or [functional-flow](functional-flow/index.md) series for a more detailed model. The [ontology guide](../ontology/index.md) explains the elements within each layer and discipline.

