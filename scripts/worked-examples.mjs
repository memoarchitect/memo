export const WORKED_EXAMPLES = [
  {
    "slug": "manual-surgical-instrument",
    "title": "Needle-holder parts and refinements",
    "source": "examples/manual-surgical-instrument/model/systems/manual_surgical_instrument/arch/logical/manual_surgical_instrument.sysml",
    "nodes": [
      {
        "id": "needleHolder",
        "name": "needleHolder",
        "type": "PhysicalAssembly",
        "col": 1,
        "row": 0
      },
      {
        "id": "jawAssembly",
        "name": "jawAssembly",
        "type": "MechanicalPart",
        "col": 0,
        "row": 1
      },
      {
        "id": "ratchetLock",
        "name": "ratchetLock",
        "type": "MechanicalPart",
        "col": 2,
        "row": 1
      }
    ],
    "edges": [
      {
        "to": "jawAssembly",
        "native": "#refinement",
        "from": "needleHolder"
      },
      {
        "to": "ratchetLock",
        "native": "#refinement",
        "from": "needleHolder"
      }
    ],
    "selected": [
      "needleHolder",
      "jawAssembly",
      "ratchetLock"
    ],
    "text": "## Follow the instrument's parts\n\n`needleHolder` records the instrument's purpose. `jawAssembly` describes the gripping surface and records patient contact, while `ratchetLock` describes maintaining the clamping force. Their contact fields differ because contact is assessed for the individual part.\n\nThe two links in the source are refinement dependencies from the instrument to the detailed records. They do **not** declare nested part ownership. Use this example to read those declarations; do not infer a complete assembly tree from the drawing.\n\nAfter reading the declarations, compare `patientContact` on the jaw and lock. The jaw supplies contact nature and duration; the lock is explicitly non-contacting. This is a more useful distinction than assigning one contact value to the entire instrument.\n"
  },
  {
    "slug": "functional-logical-physical",
    "title": "One responsibility, two implementations",
    "source": "examples/functional-logical-physical/model/systems/functional_logical_physical/arch/logical/functional_logical_physical.sysml",
    "nodes": [
      {
        "id": "actOcclusionResponse",
        "name": "actOcclusionResponse",
        "type": "OperativeAction",
        "col": 0,
        "row": 0
      },
      {
        "id": "fnLimitLinePressure",
        "name": "fnLimitLinePressure",
        "type": "SystemFunction",
        "col": 1,
        "row": 0
      },
      {
        "id": "lcPressureProtection",
        "name": "lcPressureProtection",
        "type": "LogicalComponent",
        "col": 2,
        "row": 0
      },
      {
        "id": "swPressureSupervisor",
        "name": "swPressureSupervisor",
        "type": "SoftwareModule",
        "col": 1,
        "row": 1
      },
      {
        "id": "mechReliefValve",
        "name": "mechReliefValve",
        "type": "MechanicalPart",
        "col": 2,
        "row": 1
      }
    ],
    "edges": [
      {
        "to": "fnLimitLinePressure",
        "native": "perform",
        "from": "actOcclusionResponse"
      },
      {
        "to": "lcPressureProtection",
        "native": "allocate",
        "from": "fnLimitLinePressure"
      },
      {
        "to": "swPressureSupervisor",
        "rel": "RealizedBy",
        "from": "lcPressureProtection"
      },
      {
        "to": "mechReliefValve",
        "rel": "RealizedBy",
        "from": "lcPressureProtection"
      }
    ],
    "selected": [
      "actOcclusionResponse",
      "lcPressureProtection",
      "swPressureSupervisor",
      "mechReliefValve"
    ],
    "text": "## Follow the pressure-protection decision\n\nThe operational action performs `fnLimitLinePressure`. Allocation assigns that system function to `lcPressureProtection`. Two `RealizedBy` allocations then connect the logical component to software supervision and a mechanical relief valve.\n\nThe two implementations are different parts of the design. The software pauses pumping after a high reading; the valve vents pressure above its mechanical set point. The logical component groups their shared pressure-protection responsibility without pretending that a software module and a valve are the same kind of element.\n\nFollow both realization allocations in the source. Neither allocation proves independence or establishes pressure performance; those claims require their own analysis and assessment records.\n"
  },
  {
    "slug": "software-only-medical-device",
    "title": "Code, service and deployment",
    "source": "examples/software-only-medical-device/model/systems/software_only_medical_device/arch/logical/software_only_medical_device.sysml",
    "nodes": [
      {
        "id": "swGradingModule",
        "name": "swGradingModule",
        "type": "SoftwareModule",
        "col": 1,
        "row": 0
      },
      {
        "id": "soupInference",
        "name": "soupInference",
        "type": "OTSSoftwareModule",
        "col": 0,
        "row": 0
      },
      {
        "id": "duContainerImage",
        "name": "duContainerImage",
        "type": "ContainerImage",
        "col": 2,
        "row": 0
      },
      {
        "id": "svcGrading",
        "name": "svcGrading",
        "type": "CloudService",
        "col": 1,
        "row": 1
      },
      {
        "id": "gradingContainer",
        "name": "gradingContainer",
        "type": "Container",
        "col": 1,
        "row": 2
      },
      {
        "id": "nodeCloud",
        "name": "nodeCloud",
        "type": "ProcessingNode",
        "col": 2,
        "row": 1
      },
      {
        "id": "cloudContainerRuntime",
        "name": "cloudContainerRuntime",
        "type": "ContainerRuntime",
        "col": 2,
        "row": 2
      }
    ],
    "edges": [
      {
        "to": "soupInference",
        "native": "dependency",
        "from": "swGradingModule"
      },
      {
        "to": "duContainerImage",
        "rel": "PackagedIn",
        "from": "swGradingModule"
      },
      {
        "to": "swGradingModule",
        "native": "#refinement",
        "from": "svcGrading"
      },
      {
        "to": "nodeCloud",
        "rel": "DeployedOn",
        "from": "duContainerImage"
      },
      {
        "to": "gradingContainer",
        "rel": "RunsOn",
        "from": "svcGrading"
      },
      {
        "to": "cloudContainerRuntime",
        "rel": "RunsOn",
        "from": "gradingContainer"
      },
      {
        "to": "nodeCloud",
        "rel": "RunsOn",
        "from": "cloudContainerRuntime"
      }
    ],
    "selected": [
      "swGradingModule",
      "soupInference",
      "svcGrading",
      "duContainerImage",
      "gradingContainer",
      "cloudContainerRuntime",
      "nodeCloud"
    ],
    "text": "## Separate the code from the running service\n\n`swGradingModule` wraps the grading model and handles input validation. It depends on `soupInference`, the supplied inference library. The library record carries the supplier, version, classification and known anomalies rather than copying those properties onto the application module.\n\n`svcGrading` (`CloudService`) describes the running service: its contract, discovery, update and rollback policies. A refinement dependency relates it to `swGradingModule`. `swGradingModule` `PackagedIn` `duContainerImage` (`ContainerImage`), and `DeployedOn` places that image on `nodeCloud`.\n\nAt runtime, `RunsOn` binds `svcGrading` onto `gradingContainer` (`Container`), `gradingContainer` onto `cloudContainerRuntime` (`ContainerRuntime`), and `cloudContainerRuntime` onto `nodeCloud`. Packaging (`PackagedIn`/`DeployedOn`) and execution placement (`RunsOn`) stay separate so a review can trace both build provenance and runtime isolation.\n"
  },
  {
    "slug": "embedded-infusion-pump",
    "title": "From module to installed image",
    "source": "examples/embedded-infusion-pump/model/systems/embedded_infusion_pump/arch/logical/embedded_infusion_pump.sysml",
    "nodes": [
      {
        "id": "swInfusionControl",
        "name": "swInfusionControl",
        "type": "SoftwareModule",
        "col": 0,
        "row": 0
      },
      {
        "id": "duControlImage",
        "name": "duControlImage",
        "type": "SoftwareDeploymentUnit",
        "col": 1,
        "row": 0
      },
      {
        "id": "mcuSafety",
        "name": "mcuSafety",
        "type": "ProcessingNode",
        "col": 2,
        "row": 0
      },
      {
        "id": "rteBareMetal",
        "name": "rteBareMetal",
        "type": "RTOSPartition",
        "col": 1,
        "row": 1
      },
      {
        "id": "rtControlLoop",
        "name": "rtControlLoop",
        "type": "SoftwareThread",
        "col": 2,
        "row": 1
      }
    ],
    "edges": [
      {
        "to": "duControlImage",
        "rel": "PackagedIn",
        "from": "swInfusionControl"
      },
      {
        "to": "mcuSafety",
        "rel": "DeployedOn",
        "from": "duControlImage"
      },
      {
        "to": "mcuSafety",
        "rel": "RunsOn",
        "from": "rteBareMetal"
      },
      {
        "to": "rteBareMetal",
        "rel": "RunsOn",
        "from": "rtControlLoop"
      },
      {
        "to": "swInfusionControl",
        "native": "#refinement",
        "from": "rtControlLoop"
      }
    ],
    "selected": [
      "swInfusionControl",
      "rtControlLoop",
      "duControlImage",
      "reqControlLoopDeadline",
      "runControlLoopDeadline1"
    ],
    "text": "## Follow the control software into the device\n\nThe module is the code structure. `PackagedIn` records its contribution to `duControlImage`, and `DeployedOn` records where the image is installed on `mcuSafety`. `rtControlLoop` describes the running thread bound via `RunsOn` through `rteBareMetal` (`RTOSPartition`) to `mcuSafety`. Its refinement link identifies the module it implements.\n\nThe runtime record states a 10 ms period and deadline and a 2500 µs execution-time budget. Those are design values. `reqControlLoopDeadline` states the deadline as a requirement and includes a native constraint. The verification case defines the check; `runControlLoopDeadline1` records one illustrative execution.\n\nCompare the runtime budget with the test run's measured value and tested configuration. A declared budget, a verification procedure and a test result answer different questions. The example run is illustrative; it is not evidence about a manufactured pump.\n"
  },
  {
    "slug": "connected-patient-monitor",
    "title": "Gateway connections and security boundary",
    "source": "examples/connected-patient-monitor/model/systems/connected_patient_monitor/arch/logical/connected_patient_monitor.sysml",
    "nodes": [
      {
        "id": "lcMonitor",
        "name": "lcMonitor",
        "type": "LogicalComponent",
        "col": 0,
        "row": 0
      },
      {
        "id": "lcGateway",
        "name": "lcGateway",
        "type": "LogicalComponent",
        "col": 1,
        "row": 0
      },
      {
        "id": "lcCdrService",
        "name": "lcCdrService",
        "type": "LogicalComponent",
        "col": 2,
        "row": 0
      },
      {
        "id": "tbHospitalEdge",
        "name": "tbHospitalEdge",
        "type": "TrustBoundary",
        "col": 0,
        "row": 1
      },
      {
        "id": "ifHl7Feed",
        "name": "ifHl7Feed",
        "type": "SoftwareInterface",
        "col": 1,
        "row": 1
      }
    ],
    "edges": [
      {
        "to": "lcGateway",
        "rel": "LogicalConnector",
        "from": "lcMonitor"
      },
      {
        "to": "lcCdrService",
        "rel": "LogicalConnector",
        "from": "lcGateway"
      },
      {
        "to": "ifHl7Feed",
        "rel": "CrossesTrustBoundary",
        "from": "tbHospitalEdge"
      }
    ],
    "selected": [
      "lcMonitor",
      "lcGateway",
      "spo2Item",
      "ifHl7Feed",
      "tbHospitalEdge"
    ],
    "text": "## Follow the measurement and the boundary\n\nThe bedside monitor produces the measurement. Its output item and the gateway's input item subset `spo2Item`, giving both ends the same measurement meaning. The named `exSpo2ToGateway` flow connects those item features. The diagram shows the surrounding component connectors; the source gives the flow's exact port/item path.\n\nThe gateway's hospital-side port connects to the repository through `ifHl7Feed`, a `SoftwareInterface` specifying the protocol and security criticality. `tbHospitalEdge` is a separate record. `CrossesTrustBoundary` points from that boundary to the interface it qualifies.\n\nInspect the `codes` reference on `spo2Item`: it identifies the terminology entry used for the measurement. Then inspect the boundary link. The measurement's meaning and the security assumptions at the network edge are separate records even though they concern the same data path.\n"
  },
  {
    "slug": "ivd-laboratory-system",
    "title": "Specimen transfer between physical ports",
    "source": "examples/ivd-laboratory-system/model/systems/ivd_laboratory_system/arch/logical/ivd_laboratory_system.sysml",
    "nodes": [
      {
        "id": "pSpecimenOut",
        "name": "pSpecimenOut",
        "type": "PhysicalPort",
        "col": 0,
        "row": 0
      },
      {
        "id": "pSpecimenIn",
        "name": "pSpecimenIn",
        "type": "PhysicalPort",
        "col": 1,
        "row": 0
      }
    ],
    "edges": [
      {
        "to": "pSpecimenIn",
        "native": "flow",
        "label": "exSpecimenFlow : LogicalTransfer",
        "from": "pSpecimenOut"
      }
    ],
    "selected": [
      "fluidSampleProbe",
      "fluidReactionCuvette",
      "exSpecimenFlow",
      "glucoseResult",
      "loincGlucose"
    ],
    "text": "## Read the specimen path and result separately\n\n`fluidSampleProbe` owns `pSpecimenOut`; `fluidReactionCuvette` owns `pSpecimenIn`. The source declares `exSpecimenFlow` between those port features and classifies its content as material. The diagram uses the declared port names and flow type.\n\n`glucoseResult` describes a measurement record, including its unit and timestamp requirement. Its `codes` reference points to `loincGlucose`, which supplies the terminology system and code. This record is not the specimen flowing through the tubing.\n\nFollow the exact flow endpoints in the excerpt, then compare the result's coded meaning. The example distinguishes physical specimen transfer from the representation of a laboratory result; it does not claim to model every analyzer operation.\n"
  },
  {
    "slug": "surgical-robot",
    "title": "Independent monitoring and force transfer",
    "source": "examples/surgical-robot/model/systems/surgical_robot/arch/logical/surgical_robot.sysml",
    "nodes": [
      {
        "id": "chMotionMonitor",
        "name": "chMotionMonitor",
        "type": "LogicalComponent",
        "col": 0,
        "row": 0
      },
      {
        "id": "chMotionPrimary",
        "name": "chMotionPrimary",
        "type": "LogicalComponent",
        "col": 1,
        "row": 0
      },
      {
        "id": "pDriveOut",
        "name": "pDriveOut",
        "type": "PhysicalPort",
        "col": 0,
        "row": 1
      },
      {
        "id": "pDriveIn",
        "name": "pDriveIn",
        "type": "PhysicalPort",
        "col": 1,
        "row": 1
      }
    ],
    "edges": [
      {
        "to": "chMotionPrimary",
        "rel": "IndependentOf",
        "from": "chMotionMonitor"
      },
      {
        "to": "pDriveIn",
        "native": "flow",
        "label": "exTipForce : LogicalTransfer",
        "from": "pDriveOut"
      }
    ],
    "selected": [
      "chMotionMonitor",
      "chMotionPrimary",
      "actJointDrive",
      "instrShaft",
      "elHapticGrip"
    ],
    "text": "## Read the monitoring claim before the physical path\n\nThe primary and monitoring channels are separate logical components. `IndependentOf` records the stated basis: separate sensing, power and processing. The link preserves the design claim and its rationale; it does not perform the common-cause analysis.\n\nThe physical path runs from the joint drive's output port to the instrument shaft's input port. The source names that flow `exTipForce`. Patient-contact information belongs to the shaft, while the actuator is explicitly non-contacting.\n\n`elHapticGrip` is an `OperatorInterfaceElement` because it is physical hardware the surgeon holds. This avoids representing a physical grip as a rendered software control. Compare its guarded-actuation property with the shaft's contact properties: they describe different concerns on different parts.\n"
  },
  {
    "slug": "multidimensional-layers",
    "title": "One module used by design and verification",
    "source": "examples/multidimensional-layers/model/systems/multidimensional_layers/arch/logical/multidimensional_layers.sysml",
    "nodes": [
      {
        "id": "vcLimitEnforcement",
        "name": "vcLimitEnforcement",
        "type": "VerificationCase",
        "col": 1,
        "row": 0
      },
      {
        "id": "evAuthoredVcLimitEnforcement",
        "name": "evAuthoredVcLimitEnforcement",
        "type": "MemoEvidence",
        "col": 2,
        "row": 0
      },
      {
        "id": "doseLimitCheckerRuntime",
        "name": "doseLimitCheckerRuntime",
        "type": "SoftwareThread",
        "col": 0,
        "row": 1
      },
      {
        "id": "doseLimitChecker",
        "name": "doseLimitChecker",
        "type": "SoftwareModule",
        "col": 1,
        "row": 1
      },
      {
        "id": "reqAuthoredDoseLimitChecker",
        "name": "reqAuthoredDoseLimitChecker",
        "type": "Requirement",
        "col": 2,
        "row": 1
      }
    ],
    "edges": [
      {
        "to": "doseLimitChecker",
        "native": "subject",
        "from": "vcLimitEnforcement"
      },
      {
        "to": "evAuthoredVcLimitEnforcement",
        "rel": "ProducesEvidence",
        "from": "vcLimitEnforcement"
      },
      {
        "to": "doseLimitChecker",
        "native": "#refinement",
        "from": "doseLimitCheckerRuntime"
      },
      {
        "to": "doseLimitChecker",
        "native": "satisfy",
        "from": "reqAuthoredDoseLimitChecker"
      }
    ],
    "selected": [
      "doseLimitChecker",
      "doseLimitCheckerRuntime",
      "vcLimitEnforcement",
      "evAuthoredVcLimitEnforcement"
    ],
    "text": "## Keep one record for each design element\n\n`doseLimitChecker` is the software module that rejects parameters outside hard limits. The requirement is satisfied by that module, and the verification case names the same module as its subject. Showing the module in a requirements or verification view does not create another software-module record.\n\n`doseLimitCheckerRuntime` is a different kind of record: a runtime component with period, deadline, execution-time and memory budgets. Its refinement link relates that running implementation to the code structure. Sharing a responsibility does not make the two records interchangeable.\n\n`ProducesEvidence` connects the verification case to an illustrative evidence record. Its result summary must not be read as a measured result for a real device. Follow the repeated module name in the requirement and verification statements to see how the same design record is reused.\n"
  }
];
