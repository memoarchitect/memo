# GPCA Pump: Reference Scenario-Driven Model

The Generic Patient-Controlled Analgesia (GPCA) example models infusion therapy, including dose requests, lockout and alarm responses. This walkthrough follows its scenarios into the functions, implementation and assessment records. The source is under [memo-gpca-example](https://github.com/memoarchitect/memo-gpca-example); use the smaller tutorials when creating a first project.

<a id="read-gpca-as-a-scenario-driven-model"></a>

## What GPCA models through scenarios

The GPCA model has one use case, `ucDeliverPcaTherapy`: deliver prescribed,
patient-controlled analgesia without exceeding dose or safety limits. It is
supported by three workflows and several scenarios:

| Model element | GPCA content | Why it is present |
| --- | --- | --- |
| Use case | `ucDeliverPcaTherapy` | States the clinical goal once. |
| Workflow | `wfPrepareAndStartTherapy` | Covers programming and starting a prescription. |
| Workflow | `wfManageActiveTherapy` | Covers therapy while the patient can request boluses. |
| Workflow | `wfRespondToTherapyAlarm` | Covers degraded conditions and recovery to a safe state. |
| Alternate scenario | `osLockoutBolus` | A bolus request during lockout must be rejected and logged. |
| Exception scenarios | `osOcclusionAlarm`, `osAirInLine`, `osEmptyReservoir` | Each describes a different hazard-related operational path. |
| Recovery scenario | `osPowerLoss` | Shows continued or restored therapy after power loss. |
| Functional flow | `fcPatientBolus` | Turns the selected bolus path into ordered system responsibilities. |
| Functions | acquire sensors → enforce limits → manage infusion → command pump → log | Identify exactly what the device must do on that path. |

The workflows separate preparation, active therapy and alarm response. Their scenarios identify the conditions under which the functions and risk controls must be assessed.

<a id="where-gpca-comes-from"></a>

The [case-study overview](../case-studies/gpca/index.md#where-the-design-comes-from) lists the public sources used by the model.

## Meet the model through one scenario

A patient presses the bolus button during the lockout interval. What should
happen, and how would you check the model answers correctly? Follow the
question through the layers:

1. **Operational.** `gpca_context.sysml` gives you the patient
   (`actorPatient`), the nurse, the ward context, and the foreseeable use
   errors. `gpca_operational.sysml` holds the `oaRequestBolus` activity and
   the `osLockoutBolus` scenario, an *alternate* path: a patient pressing early
   is expected behavior, not an error path.
2. **Functional.** `gpca_behavior_subsystems.sysml` defines the functions.
`gpca_system.sysml` organizes their positions in `fcPatientBolus`.
The chain senses the request, checks lockout and maximum dose, commands flow, actuates and logs.
3. **Implementation.** `gpca_architecture.sysml` holds the software modules
   (`infusionMgr`, `alarm`, …) and the hardware assemblies;
   `gpca_interfaces.sysml` declares the component exchanges between their ports.
4. **Assurance.** `gpca_risk.sysml` carries dedicated
   `SafetyRelatedCharacteristic`, `HazardCause`, `Hazard`,
   `SequenceOfEvents`, `HazardousSituation`, `Harm`, `Risk`,
   `RiskControlMeasure`, `ResidualRisk`, `Benefit`, and
   `OverallResidualRiskEvaluation` elements, including the over-infusion
   chain. `gpca_verification.sysml` carries the lockout verification cases
   and evidence, and `gpca_trace.sysml` the typed links that make the whole
   path reviewable.

```mermaid
flowchart LR
    Patient[PatientUser] --> Request[OperativeAction: request bolus]
    Request --> Scenario[OperativeScenario: bolus during lockout]
    Scenario --> Chain[FunctionalFlow: patient bolus]
    Chain --> Limit[SystemFunction: enforce limits]
    Limit --> IM[SoftwareComponent: Infusion_Manager]
    Limit --> Req[Requirement: lockout]
    Req --> VC[VerificationCase: lockout test]
    VC --> Ev[Evidence: test report]
```

## Read the actual SysML

The following excerpts are included from the GPCA model files, so they are the
model as it compiles. They show the distinction between model content and a
viewpoint. The catalog declares the facts; a view selects the facts needed for
one review question.

### 1. One use case, realized by several workflows

The use case is the goal. It is not duplicated as a separate "user goal"
element. Its actors are native SysML `actor` features, and the system that
supports it is its `subject`.

```sysml
use case ucDeliverPcaTherapy : OperationalUseCase {
    attribute :>> useCaseKind = UseCaseKind::care;
    @MemoIdentity { :>> providedId = "UC-001"; :>> label = "Deliver patient controlled analgesia"; }
    attribute :>> goalStatement = "Deliver prescribed analgesia safely while allowing patient-controlled bolus requests within configured limits.";
    attribute :>> trigger = "A clinician starts prescribed patient-controlled analgesia therapy.";
    attribute :>> successOutcome = "The patient receives prescribed analgesia without exceeding dose, lockout, or safety limits.";
    ref :>> useContext = hospitalWardContext;
    subject :>> supportingSystem = gpcaPump;
    actor nurseInitiator = actorNurse;
    actor patientActor = actorPatient;
    actor prescriberActor = actorPrescriber;
    actor pharmacistActor = actorPharmacist;
}
```

Three workflows realize that one goal, each with `RealizesUseCase`:

```sysml
connection : RealizesUseCase connect wfPrepareAndStartTherapy to ucDeliverPcaTherapy;
connection : RealizesUseCase connect wfManageActiveTherapy to ucDeliverPcaTherapy;
connection : RealizesUseCase connect wfRespondToTherapyAlarm to ucDeliverPcaTherapy;
```

### 2. A workflow has scenarios; each scenario owns its operational activity

`osLockoutBolus` is an alternate path in active therapy (`scenarioKind` is
`alternate`). The workflow owns the scenario.
The scenario owns its activity: an action flow of operational steps for that path. A different scenario has a different activity; it is not one shared
generic activity.

```sysml
action osLockoutBolus : OperativeScenario {
    attribute :>> scenarioKind = ScenarioKind::alternate;
    @MemoIdentity { :>> providedId = "OS-002"; :>> label = "Bolus request during lockout"; }
    attribute :>> preCondition = "basal infusion active; lockout interval running";
    attribute :>> postCondition = "request ignored, logged; basal continues unchanged";
    attribute :>> pathSummary = "Patient presses bolus button during lockout > infusion manager rejects request > event logged > no additional drug delivered.";
    @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §4.1.9 PATIENT BOLUS mode (lockout requirements)"; }

    action oaRejectBolusDuringLockout : OperativeAction {
        @MemoIdentity { :>> label = "Reject bolus during lockout"; }
        action checkLockout; action rejectAndLog;
        first start then checkLockout; first checkLockout then rejectAndLog; first rejectAndLog then done;
    }
}
```

The scenario refines the use case it is a path of:

```sysml
#refinement dependency wfManageActiveTherapy::osLockoutBolus to ucDeliverPcaTherapy;
```

### 3. A functional chain names the system responsibilities on the path

A `FunctionalFlow` orders the system work. Each step uses `action <step> :> <function>` to perform a function at one position.
The function can appear in several chains while each position keeps its identity. A step's items
subset the exchange items, and a `flow` joins two steps where one's output is
the next one's input.

```sysml
action fcPatientBolus : FunctionalFlow {
    @MemoIdentity { :>> providedId = "FC-001"; :>> label = "Patient bolus chain"; }
    attribute :>> flowCategory = FunctionalFlowKind::nominal;
    attribute :>> endToEndLatencyBudgetMs = 100 [milli*s];
    attribute :>> safetyRelevant = true;
    attribute :>> securityRelevant = false;
    doc /* Bolus button press through lockout/max-dose check to pump actuation and logging. */
    action fcsBolusSense :> fnAcquireSensors {
        @MemoIdentity { :>> providedId = "FCS-001"; :>> label = "Sense bolus request"; }
        out item bolusRequest :> ddBolusRequest;
    }
    action fcsBolusValidate :> fnEnforceLimits {
        @MemoIdentity { :>> providedId = "FCS-002"; :>> label = "Check lockout and max dose"; }
        in item prescription :> ddPrescription;
    }
    action fcsBolusCommand :> fnManageInfusion {
        @MemoIdentity { :>> providedId = "FCS-003"; :>> label = "Command bolus flow"; }
        out item flowCommand :> cdFlowCommand;
    }
    action fcsBolusActuate :> fnCommandPump {
        @MemoIdentity { :>> providedId = "FCS-004"; :>> label = "Actuate pump motor"; }
        in item flowCommand :> cdFlowCommand;
    }
    action fcsBolusLog :> fnLogEvents {
        @MemoIdentity { :>> providedId = "FCS-005"; :>> label = "Log bolus outcome"; }
        out item eventRecord :> ddEventRecord;
    }
    first fcsBolusSense then fcsBolusValidate;
    first fcsBolusValidate then fcsBolusCommand;
    first fcsBolusCommand then fcsBolusActuate;
    first fcsBolusActuate then fcsBolusLog;
    flow from fcsBolusCommand.flowCommand to fcsBolusActuate.flowCommand;
}
```

### 4. A viewpoint selects the model for a review

The scenario-sequence view does not define another scenario model. It selects
operational scenarios and functional chains from the GPCA catalog and presents
them as a sequence diagram, under the operational viewpoint.

```sysml
package memo_examples_gpca_pump_viewpoints_operational_views_operational_scenario_sequence_view {
    private import memo::*;
    private import ScalarValues::*;


    view gpcaScenarioSequenceView : MemoDiagramView {
        expose memo_examples_gpca_pump_viewpoints_operational_views_operational_scenario_sequence_view::*;
        attribute depth = 2;
        @MemoIdentity { :>> providedId = "VIEW-BHV-002"; :>> label = "GPCA_ScenarioSequenceView"; :>> shortDescription = "Key therapy and alarm scenarios rendered as sequences over the functional chains."; }
        attribute :>> outputKind = (ViewOutputKind::diagram);
        attribute :>> presentationKind = (PresentationKind::activityDiagram);
        attribute :>> viewKind = DiagramViewKind::sequence;
        attribute :>> diagramType = "seq";
        attribute :>> dataSourceDescription = "GPCA system scenarios, functional chains, and chain steps";
        attribute :>> autoPopulate = true;
        attribute :>> queryDescription = "Include system scenarios with the functional chains and steps that realize them.";
        part :>> selectionQuery {
            @MemoIdentity { :>> providedId = "QRY-BHV-102"; :>> label = "GPCA_ScenarioSequenceQuery"; }
            attribute :>> includeElementKinds = ("OperativeScenario", "FunctionalFlow");
            attribute :>> includeLayers = ("operational", "system");
            attribute :>> selectionExpression = "product == 'GPCA'";
            attribute :>> rationaleText = "Auto-populate scenario sequences from the system layer.";
        }
        ref :>> viewpointDefinition = operationalViewpoint;
    }
}
```

<a id="how-the-viewpoints-work-together"></a>

The [viewpoint guide](../case-studies/gpca/viewpoints.md) explains the review concerns. The [view catalog](../case-studies/gpca/views.md) lists the diagram and document views.

## Model source: what each catalog file contains

The entrypoint is `model/methodology/project.sysml`. It imports the catalog and the
views and declares the method binding; it does not duplicate model content. The catalog contains the canonical
elements. The views select and present those elements for a review question.

| Catalog file | Read it when you need to understand… |
| --- | --- |
| `gpca_context.sysml` | users, intended use, ward context, external actors, and use errors |
| `gpca_operational.sysml` | activities, workflows, and operational scenarios |
| `gpca_behavior_actions.sysml`, `gpca_behavior_modes.sysml` | action behavior and operating modes behind a scenario |
| `gpca_behavior_subsystems.sysml` | system functions and their exchanges |
| `gpca_system.sysml` | functional flows, functional scenarios, and capabilities |
| `gpca_requirements.sysml` | needs, system requirements, constants, notifications, and derived constraints |
| `gpca_architecture.sysml`, `gpca_interfaces.sysml`, `gpca_physical.sysml` | logical components, software and hardware assemblies, ports, and typed exchanges |
| `gpca_risk.sysml`, `gpca_analysis.sysml` | hazards, controls, FMEA/fault-tree analysis, and safety links |
| `gpca_cybersecurity.sysml` | assets, threats, mitigations, and cybersecurity links |
| `gpca_verification.sysml` | verification and validation cases, results, and evidence |
| `gpca_formal_behavior.sysml` | formal behavior artifacts where the safety analysis needs them |
| `gpca_trace.sysml` | typed cross-layer relationships; search here after finding an element in another catalog file |

<a id="the-gpca-views-and-the-question-each-answers"></a>
<a id="what-the-complete-gpca-model-demonstrates"></a>

<a id="where-this-sits-in-memo"></a>

## Model coverage

| Part of the ontology | Definitions it uses | Reference |
| --- | --- | --- |
| Operational | `IntendedUse`, `OperationalCapability`, `OperationalEntity`, `OperativeAction`, `OperativeScenario`, `OperationalUseCase`, `OperationalWorkflow`, `UseCase`, `UseContext`, `User` | [Operational](../ontology/operational.md) |
| Functional | `BehaviorProperty`, `ComponentFunction`, `Contract`, `FunctionalFlow`, `ModeConfiguration`, `StateMachine`, `SystemFunction`, `TimingConstraint` | [Functional](../ontology/functional.md) |
| Logical | `LogicalComponent`, `System` | [Logical](../ontology/logical.md) |
| Implementation | `HardwareAssembly`, `InterfaceItem`, `PhysicalAssembly`, `PhysicalPort`, `SoftwareDataPort`, `SoftwareModule`, `SoftwarePort`, `SoftwareSystem` | [Implementation](../ontology/implementation.md) |
| Realization | `MemoryDevice`, `ProcessingNode`, `RuntimeEnvironment`, `SoftwareDeploymentUnit` | [Realization](../ontology/realization.md) |
| Requirements | `Need`, `NotificationSpec`, `Requirement`, `SystemConstant` | [Requirements](../ontology/requirements.md) |
| Safety and risk | `Benefit`, `DetectionMethod`, `FMEAAction`, `FMEAWorksheet`, `FailureCause`, `FailureEffect`, `FailureMode`, `FaultTree`, `FaultTreeNode`, `Harm`, `Hazard`, `HazardCause`, `HazardousSituation`, `MinimalCutSet`, `OverallResidualRiskEvaluation`, `ReasonablyForeseeableMisuse`, `ResidualRisk`, `Risk`, `RiskControlMeasure`, `RiskMatrix`, `SafetyRelatedCharacteristic`, `SequenceOfEvents` | [Safety and risk](../ontology/safety-risk.md) |
| Cybersecurity | `CyberHazard`, `CyberMitigation`, `CyberRisk`, `CybersecurityAsset`, `SecurityRequirement`, `Threat`, `TrustBoundary`, `Vulnerability` | [Cybersecurity](../ontology/cybersecurity.md) |
| Human factors | `UseError` | [Human factors](../ontology/human-factors.md) |
| Verification and validation | `ValidationCase`, `VerificationCase` | [Verification and validation](../ontology/verification-validation.md) |
| Core | `Citation`, `MemoEvidence`, `MemoItem`, `MemoState` | [Core](../reference/areas/core.md) |
| Views and methodology | `MarkdownDocumentSource`, `MemoCybersecurityAssessmentView`, `MemoCybersecurityThreatModelView`, `MemoDiagramView`, `MemoDocumentView`, `MemoUsabilityEngineeringView`, `MethodologyDefinition`, `ModelMethodBinding`, `Performance`, `RegulatedDevice` | [Views and methodology](../reference/areas/viewpoints.md) |

**MEMO relationships it uses:**

- `AppliesInContext`
- `AssessedAgainst`
- `BindsToInterface`
- `BuildsInto`
- `Causes`
- `CommitsUseError`
- `ComponentExchange`
- `ConformsTo`
- `ContainsEvent`
- `CrossesTrustBoundary`
- `DataInterface`
- `DeploysTo`
- `DerivesCyberRequirement`
- `DerivesFrom`
- `DetectedBy`
- `EnablesUseCase`
- `EstimatedFor`
- `EvaluatedIn`
- `Exploits`
- `FunctionalTransfer`
- `Governs`
- `HasFailureMode`
- `HostedBy`
- `ImpactsSafety`
- `InputToGate`
- `Interface`
- `LogicalConnector`
- `LogicalInterface`
- `Mitigates`
- `PhysicalInterface`
- `ProducesEvent`
- `ProducesEvidence`
- `RealizedBy`
- `RealizedByScenario`
- `RealizesUseCase`
- `ReducedBy`
- `RequiresCapability`
- `TestedByUsability`
- `ThreatenedBy`
- `TracesRisk`
- `TracesToDocument`
- `Validates`
- `WeighedAgainst`

See [Relationships](../reference/building-blocks.md#relationships) for what each one claims and which ends are legal.

**Native SysML relationships it uses:** `actor`, `subject`, `perform`, `allocate`, `satisfy`, `dependency`, `#refinement`, `flow`, `bind`, succession (`first … then`), `transition`, `expose`.
