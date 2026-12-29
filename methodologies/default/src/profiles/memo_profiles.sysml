package memo_methodology_profiles {
    private import ScalarValues::*;

    private import memo_methodology_core::*;
    private import memo_methodology_rules::*;
    private import memo_methodology_patterns::*;
    private import memo_methodology_workflow::*;
    private import memo_methodology_gates::*;
    private import memo_rules_closure::*;
    private import memo_viewpoints_catalog::*;
    private import memo_viewpoints_context_context_viewpoint::*;
    private import memo_viewpoints_operational_operational_viewpoint::*;
    private import memo_viewpoints_functional_functional_viewpoint::*;
    private import memo_viewpoints_logical_logical_viewpoint::*;
    private import memo_viewpoints_software_software_viewpoint::*;
    private import memo_viewpoints_physical_physical_viewpoint::*;
    private import memo_viewpoints_requirements_requirements_viewpoint::*;
    private import memo_viewpoints_risk_risk_viewpoint::*;
    private import memo_viewpoints_cybersecurity_cybersecurity_viewpoint::*;
    private import memo_viewpoints_usability_usability_viewpoint::*;
    private import memo_viewpoints_verification_verification_viewpoint::*;

    private import memo_viewpoints_stakeholders_concerns::*;
    private import memo_core_enumerations::*;
    private import memo_core_methodology_scope::*;

    private import memo_core_common::*;
    part mdCoreLibrary : MethodologyLibrary {
        @MemoIdentity { :>> providedId = "METHLIB-001"; :>> label = "MedicalDeviceMethodologyLibrary"; }
        attribute :>> version = "1.2.2";
        attribute :>> domain = "medical device modeling";
        doc /* Methodology layer for selecting, restricting, sequencing, tailoring, and lightly extending use of the medical-device ontology. */
    }

    // The default methodology deliberately selects everything the project's
    // resolved reusable packages provide. That is what `scopeMode` exists to
    // say: `allAvailable` is an authored decision, not an empty list that the
    // resolver silently reads as "allow everything". Under `allAvailable` this
    // package imports nothing publicly — a methodology selects by its
    // package's public imports, and stating both would leave two competing
    // answers to the same question.
    //
    // Before the flip this methodology carried a narrower `includedLayer` /
    // `includedModule` pair that nothing consumed: effective scope came from
    // the separate `mdCoverageScope : MethodologyScope` part, whose lists said
    // "all five architecture layers, all five assurance disciplines". Folding
    // that into `allAvailable` preserves the effective result and removes the
    // second scope authority.
    part mdDefaultDefinition : MethodologyDefinition {
        @MemoIdentity { :>> providedId = "METH-MD-DEFAULT"; :>> label = "MedicalDeviceDefault"; }
        attribute :>> version = "1.2.2";
        attribute :>> domain = "medical device modeling";
        doc /* MEMO default medical-device methodology. Selects every layer, discipline, standard, artifact kind, and viewpoint the resolved ontology and extension packages provide. */
        attribute :>> scopeMode = ScopeModeKind::allAvailable;
    }

    part useRiskAndResidualRule : ElementUsageRule {
        @MemoIdentity { :>> providedId = "RULE-001"; :>> label = "UseRiskAndResidualRisk"; }
        attribute :>> elementTypeName = "Risk,ResidualRisk,RiskMatrix";
        attribute :>> strength = RuleStrengthKind::recommended;
        attribute :>> rationaleText = "Even a light methodology should distinguish pre- and post-mitigation risk and assess against a matrix.";
    }

    part requireVerifiedByRule : RelationUsageRule {
        @MemoIdentity { :>> providedId = "RULE-002"; :>> label = "VerifiedBysRequired"; }
        attribute :>> relationTypeName = "verifiedBy";
        attribute :>> strength = RuleStrengthKind::required;
        attribute :>> rationaleText = "Safety-relevant requirements and controls shall trace to verification.";
    }

    part lightRiskPattern : ModelingPattern {
        @MemoIdentity { :>> providedId = "PAT-001"; :>> label = "LightRiskBeforeAfterPattern"; }
        attribute :>> intent = "Model hazard chain, before/after mitigation risk, controls, and residual evaluation in a lightweight way.";
        attribute :>> stage = WorkflowStageKind::risk;
        attribute :>> strength = RuleStrengthKind::recommended;
    }

    part lightTracePattern : ModelingPattern {
        @MemoIdentity { :>> providedId = "PAT-002"; :>> label = "CoreTracePattern"; }
        attribute :>> intent = "Need or risk to requirement, requirement to architecture, requirement/control to verification.";
        attribute :>> stage = WorkflowStageKind::requirements;
        attribute :>> strength = RuleStrengthKind::required;
    }

    // The default method: the rows of the method map, and the steps a family works through in
    // each, at the system of systems and at each system. A step's label is what it asks for, as a verb
    // phrase; `objectiveDescription` says how; `exitCriteria` says when it is done. `outputKinds` and the
    // rules a step is `#DoneWhen` say when its own work is done; the rules it is `#LinkedWhen` say when it is
    // linked to the other layers. Teams start in any row; nothing waits for anything.

    // ── The rows of the method map ───────────────────────────────────────────

    part layerContext : MethodLayer {
        attribute :>> elementKinds = ("OperationalParticipant", "User", "MemoActor", "OperationalEntity", "IntendedUse", "UseContext", "UseEnvironment");
        @MemoIdentity { :>> providedId = "ROW-ARC-0"; :>> label = "Context"; }
        doc /* Who and what is around it: users, organizations, external systems. */
        attribute :>> axis = MethodAxisKind::architecture;
        attribute :>> stages = (WorkflowStageKind::context);
        ref :>> layerViewpoints = (vpSystemContext, contextViewpoint);
    }
    part taskClinicalWork : MethodWorkTask {
        @MemoIdentity { :>> label = "Clinical Procedures"; }
        attribute :>> taskKind = MethodTaskKind::decomposition;
        attribute :>> primary = true;
        attribute :>> taskLevel = "clinical";
        attribute :>> taskSubjectKind = "ClinicalUseCase";
        attribute :>> taskWorkflowKind = "ClinicalWorkflow";
        attribute :>> taskScenarioKind = "ClinicalScenario";
        attribute :>> taskStepKind = "ClinicalStep";
        attribute :>> taskRelationshipKind = "realizesUseCase";
        attribute :>> objectiveDescription = "Describe the clinical procedures: their use cases and the workflows, scenarios and steps that carry them out, independently of a product.";
        attribute :>> reviewDescription = "Review each use case, its workflows, nominal and alternate paths, and the steps in each path.";
        ref :>> taskViewpoint = vpScenario;
    }
    part taskOperationalWork : MethodWorkTask {
        @MemoIdentity { :>> label = "Operational"; }
        attribute :>> taskKind = MethodTaskKind::decomposition;
        attribute :>> primary = true;
        attribute :>> taskLevel = "operational";
        attribute :>> taskSubjectKind = "OperationalUseCase";
        attribute :>> taskWorkflowKind = "OperationalWorkflow";
        attribute :>> taskScenarioKind = "OperativeScenario";
        attribute :>> taskStepKind = "OperativeAction";
        attribute :>> taskRelationshipKind = "realizesUseCase";
        attribute :>> objectiveDescription = "Describe how the work is done with this system: its use cases, workflows, scenarios and activities. Each workflow refines a clinical step, and its steps are carried out by functions.";
        attribute :>> reviewDescription = "Review each use case, its workflows, nominal and alternate paths, and the steps in each path.";
        ref :>> taskViewpoint = vpScenario;
    }
    part layerOperational : MethodLayer {
        attribute :>> workbench = "operational";
        ref :>> workTasks = (taskClinicalWork, taskOperationalWork);
        attribute :>> elementKinds = ("ScenarioStep", "ClinicalStep", "OperativeAction", "TaskDifficultyAssessment", "OperationalParticipant", "User", "MemoActor", "ArchitectureDescription", "ModelKind", "CorrespondenceRule", "UseContext", "UseEnvironment", "Scenario", "ClinicalScenario", "OperativeScenario", "IntendedUse", "OperationalEntity", "OperationalCapability", "UseCase", "ClinicalUseCase", "OperationalUseCase", "Workflow", "ClinicalWorkflow", "OperationalWorkflow", "WorkflowResource");
        @MemoIdentity { :>> providedId = "ROW-ARC-1"; :>> label = "Operational"; }
        doc /* What users need to accomplish. */
        attribute :>> axis = MethodAxisKind::architecture;
        attribute :>> stages = (WorkflowStageKind::operational);
        ref :>> layerViewpoints = (vpUseCase, vpClinicalWorkflow, vpScenario, operationalViewpoint);
    }
    part taskFunctionalTree : MethodWorkTask {
        @MemoIdentity { :>> label = "Functional tree"; }
        attribute :>> taskKind = MethodTaskKind::decomposition;
        attribute :>> primary = true;
        attribute :>> taskSubjectKind = "SystemFunction";
        attribute :>> taskAllocationKinds = ("System", "SystemOfSystems", "LogicalComponent");
        attribute :>> objectiveDescription = "Break down what this system must do, and allocate each function to a system, a system of systems or a logical component.";
        attribute :>> reviewDescription = "Review the functional breakdown and functions that still need realization.";
        ref :>> taskViewpoint = vpFunctionalArchitecture;
    }
    part taskFunctionalFlows : MethodWorkTask {
        @MemoIdentity { :>> label = "Functional flows"; }
        attribute :>> taskKind = MethodTaskKind::sequence;
        attribute :>> primary = true;
        attribute :>> taskSubjectKind = "FunctionalFlow";
        attribute :>> taskReferenceKind = "SystemFunction";
        attribute :>> taskRelationshipKind = "performs";
        attribute :>> objectiveDescription = "Describe a path through the system functions. Reuse the functions in the tree; a flow step calls a function.";
        attribute :>> reviewDescription = "Review the steps, their order and the system functions they call.";
        ref :>> taskViewpoint = vpFunctionalFlow;
    }
    part taskFunctionRealization : MethodWorkTask {
        @MemoIdentity { :>> label = "Realization and allocation"; }
        attribute :>> taskKind = MethodTaskKind::realization;
        attribute :>> primary = false;
        attribute :>> taskSubjectKind = "SystemFunction";
        attribute :>> taskImplementationKind = "ComponentFunction";
        attribute :>> taskAllocationKinds = ("SoftwareComponent", "HardwareComponent");
        attribute :>> taskRelationshipKind = "realizes";
        attribute :>> objectiveDescription = "Realize a system function with component functions. Allocate each component function to the one software or hardware component responsible for it.";
        attribute :>> reviewDescription = "Review the system function, its realizing component functions and their allocated components.";
        ref :>> taskViewpoint = vpFunctionalArchitecture;
    }
    part layerFunctional : MethodLayer {
        attribute :>> workbench = "functional";
        ref :>> workTasks = (taskFunctionalTree, taskFunctionalFlows, taskFunctionRealization);
        attribute :>> elementKinds = ("BehaviorProperty", "Contract", "TimingConstraint", "MemoFunction", "SystemFunction", "ComponentFunction", "FunctionalExchange", "FunctionalTransfer", "FunctionalFlow", "FunctionalScenario", "FunctionalStep");
        @MemoIdentity { :>> providedId = "ROW-ARC-2"; :>> label = "Functional"; }
        doc /* What the system has to accomplish. */
        attribute :>> axis = MethodAxisKind::architecture;
        attribute :>> stages = (WorkflowStageKind::functional);
        ref :>> layerViewpoints = (vpFunctionalArchitecture, vpFunctionalFlow, functionalViewpoint);
    }
    part layerLogical : MethodLayer {
        attribute :>> workbench = "architecture";
        attribute :>> elementKinds = ("DesignDecision", "ADRArtifact", "ComponentFunction", "StateMachine", "ModeConfiguration", "BehaviorTree", "BehaviorTreeNode", "BehaviorTreeControlNode", "BehaviorTreeDecoratorNode", "BehaviorTreeActionNode", "BehaviorTreeConditionNode", "BehaviorTreeSubTree", "SystemOfSystems", "System", "VirtualSystem", "Subsystem", "LogicalComponent", "ComponentContainer", "Layer", "LogicalPort", "LogicalInterface", "LogicalExchangeItem", "LogicalExchange", "LogicalTransfer", "IsolationBoundary", "FaultContainmentRegion");
        @MemoIdentity { :>> providedId = "ROW-ARC-3"; :>> label = "Logical"; }
        doc /* How the system will work. */
        attribute :>> axis = MethodAxisKind::architecture;
        attribute :>> stages = (WorkflowStageKind::logical);
        ref :>> layerViewpoints = (vpLogicalArchitecture, vpInternalInterconnection, vpSequenceInteraction, vpStateMode, logicalArchitectureViewpoint);
    }
    part layerImplementation : MethodLayer {
        attribute :>> workbench = "architecture";
        attribute :>> treeKinds = ("PhysicalElement", "SoftwareElement");
        attribute :>> elementKinds = ("PhysicalElement", "HardwareSystem", "HardwareSubsystem", "PhysicalAssembly", "PhysicalSubassembly", "HardwareAssembly", "PhysicalComponent", "HardwareComponent", "AcousticComponent", "ThermalComponent", "ElectricalComponent", "ElectronicComponent", "PowerSupply", "Battery", "Cable", "ConnectorPin", "PhysicalConnectorPart", "NetworkMedium", "NetworkInterface", "FluidicComponent", "PneumaticComponent", "MechanicalPart", "Enclosure", "ManufacturingFixture", "ManufacturingTooling", "OpticalComponent", "Sensor", "Actuator", "PhysicalPort", "AnalogPort", "VoltageSignalPort", "CurrentLoopPort", "AnalogAudioPort", "VgaPort", "DigitalPort", "SerialPort", "UartPort", "Rs232Port", "Rs485Port", "SpiPort", "SpiControllerPort", "SpiPeripheralPort", "I2cPort", "I2cControllerPort", "I2cTargetPort", "CanPort", "CanFdPort", "UsbPort", "Usb2Port", "Usb3Port", "Usb3Gen1Port", "Usb3Gen2Port", "Usb3Gen2x2Port", "Usb4Port", "EthernetPort", "Ethernet100BaseTxPort", "Ethernet1000BaseTPort", "Ethernet10GBaseTPort", "EtherCatPort", "ProfinetPort", "EtherNetIpPort", "VideoPort", "HdmiPort", "DisplayPortPort", "DviPort", "MipiDsiPort", "WirelessPort", "WifiPort", "BluetoothPort", "NfcPort", "DiscretePort", "PulsePort", "PowerPort", "MainsPowerPort", "DcSupplyPort", "PhysicalInterface", "PhysicalFlow", "PhysicalTransfer", "DataMapping", "SoftwareComponent", "SoftwareProcess", "SoftwareThread", "FirmwareComponent", "CloudService", "CloudDataStore", "OTSSoftwareComponent", "SoftwareElement", "SoftwareSystem", "SoftwareSubsystem", "SoftwareModule", "SoftwareSubprogram", "Algorithm", "DataModel", "ConfigurationArtifact", "DataItem", "SOUPSoftwareModule", "OTSSoftwareModule", "APICall", "SBOMEntry", "SoftwareBillOfMaterials", "SoftwareInterface", "InterfaceItem", "DataInterface", "SoftwarePort", "SoftwareDataPort", "SoftwareEventPort", "SoftwareEventDataPort", "ComponentExchange", "UserInterface", "UIElement", "OperatorInterfaceElement", "ScreenCapture", "UIAction", "InteractionFlow");
        @MemoIdentity { :>> providedId = "ROW-ARC-4"; :>> label = "Implementation"; }
        doc /* How it is built. */
        attribute :>> axis = MethodAxisKind::architecture;
        attribute :>> stages = (WorkflowStageKind::implementation);
        ref :>> layerViewpoints = (vpSoftwareComponents, vpHardwareArchitecture, vpUILayout, softwareViewpoint);
    }
    part layerRealization : MethodLayer {
        attribute :>> elementKinds = ("SoftwareDeploymentUnit", "ContainerImage", "BuildStep", "RuntimeEnvironment", "OperatingSystem", "OperatingSystemKernel", "RTOSPartition", "Hypervisor", "ContainerRuntime", "Container", "FlowSpecification", "EndToEndFlow", "ProcessingNode", "MemoryDevice");
        @MemoIdentity { :>> providedId = "ROW-ARC-5"; :>> label = "Realization"; }
        doc /* How it is assembled and deployed. */
        attribute :>> axis = MethodAxisKind::architecture;
        attribute :>> stages = (WorkflowStageKind::realization);
        attribute :>> workbench = "architecture";
        attribute :>> placedBy = ("deployedOn", "packagedIn", "runsOn");
        ref :>> layerViewpoints = (vpPhysicalArchitecture, vpNetworkDeployment, physicalViewpoint);
    }
    part disciplineRequirements : MethodLayer {
        attribute :>> elementKinds = ("ProductFeature", "RiskDriver", "Requirement", "SystemConstant", "NotificationSpec", "Need");
        @MemoIdentity { :>> providedId = "ROW-ASR-1"; :>> label = "Requirements"; }
        doc /* What the device must do, and why. */
        attribute :>> axis = MethodAxisKind::assurance;
        attribute :>> stages = (WorkflowStageKind::requirements);
        ref :>> layerViewpoints = (vpRequirementsTraceability, requirementsViewpoint);
        attribute :>> linkDescription = "needs from Operational · satisfied by Functional and Logical";
        attribute :>> importable = true;
    }
    part disciplineSafetyRisk : MethodLayer {
        attribute :>> elementKinds = ("FMEAWorksheet", "FailureMode", "FailureEffect", "FailureCause", "DetectionMethod", "FMEAAction", "FaultTree", "FaultTreeNode", "MinimalCutSet", "HAZOPStudy", "HAZOPNode", "HAZOPDeviation", "ReasonablyForeseeableMisuse", "Risk", "ResidualRisk", "RiskMatrix", "SafetyRelatedCharacteristic", "RiskItem", "Hazard", "SequenceOfEvents", "HazardCause", "HazardousSituation", "Harm", "RiskControlMeasure", "Benefit", "OverallResidualRiskEvaluation", "PostMarketSurveillance", "RiskAnalysisEssentialPerformance", "RiskAnalysisAdverseEvent", "RiskAnalysisClinicalStudyHazard");
        @MemoIdentity { :>> providedId = "ROW-ASR-2"; :>> label = "Safety and risk"; }
        doc /* What can go wrong, and how it is controlled. */
        attribute :>> axis = MethodAxisKind::assurance;
        attribute :>> stages = (WorkflowStageKind::risk);
        ref :>> layerViewpoints = (vpRiskChain, riskViewpoint);
        attribute :>> standardReference = "ISO 14971";
        attribute :>> linkDescription = "hazards from Operational scenarios · failure modes in Functional · controls placed in Logical and Implementation";
        attribute :>> importable = true;
    }
    part disciplineCybersecurity : MethodLayer {
        attribute :>> elementKinds = ("SecurityAssessmentScope", "CybersecurityAsset", "StoredInformation", "AttackSurface", "AttackSurfaceExclusion", "Threat", "Vulnerability", "CyberHazard", "CyberRisk", "CyberMitigation", "SecurityRequirement", "TrustBoundary", "ThreatActor", "AttackTechnique", "SecurityProperty", "CybersecurityAssumption", "AttackPath", "SecurityAssessmentCase", "SecurityFinding", "SecurityAssessmentReport", "PostmarketProcess", "CyberRiskAssessment", "VulnerabilityAssessment");
        @MemoIdentity { :>> providedId = "ROW-ASR-3"; :>> label = "Cybersecurity"; }
        doc /* What can be attacked, and how it is mitigated. */
        attribute :>> axis = MethodAxisKind::assurance;
        attribute :>> stages = (WorkflowStageKind::security);
        ref :>> layerViewpoints = (vpCybersecurity, cybersecurityViewpoint);
        attribute :>> linkDescription = "trust boundaries in Logical · SOUP and SBOM in Implementation · exposed assets in Realization";
    }
    part disciplineHumanFactors : MethodLayer {
        attribute :>> elementKinds = ("UseError", "CriticalTask", "HazardRelatedUseScenario");
        @MemoIdentity { :>> providedId = "ROW-ASR-4"; :>> label = "Human factors"; }
        doc /* How people use it safely. */
        attribute :>> axis = MethodAxisKind::assurance;
        attribute :>> stages = (WorkflowStageKind::humanFactors);
        ref :>> layerViewpoints = (vpHumanFactors, vpUiFlow, usabilityViewpoint);
        attribute :>> standardReference = "IEC 62366-1";
        attribute :>> linkDescription = "use errors in Operational tasks · screens in Implementation";
    }
    part disciplineVerification : MethodLayer {
        attribute :>> elementKinds = ("TestWorkflow", "TestScenario", "TestStep", "VerificationCase", "ValidationCase", "TestRun", "ClinicalEvaluation");
        @MemoIdentity { :>> providedId = "ROW-ASR-5"; :>> label = "Verification and validation"; }
        doc /* How we know it works, and the evidence. */
        attribute :>> axis = MethodAxisKind::assurance;
        attribute :>> stages = (WorkflowStageKind::verificationStage);
        ref :>> layerViewpoints = (vpVerificationCoverage, vpValidationCoverage, vpEvidenceTraceability, verificationViewpoint);
        attribute :>> linkDescription = "verifies requirements, functions, interfaces and controls · validates the use in Operational";
        attribute :>> importable = true;
    }

    // ── The system of systems ────────────────────────────────────────────────

    action stepSosContext : MethodologyWorkflowStep {
        @MemoIdentity { :>> providedId = "STEP-SOS-01"; :>> label = "Declare the systems"; }
        attribute :>> stage = WorkflowStageKind::context;
        attribute :>> level = MethodLevelKind::systemOfSystems;
        ref :>> role = projectLead;
        ref :>> guideViewpoint = vpSystemContext;
        attribute :>> outputKinds = ("SystemOfSystems", "System");
        attribute :>> objectiveDescription = "State the system of systems and the systems it is made of, to any depth.";
        attribute :>> entryCriteria = "The family is chosen.";
        attribute :>> exitCriteria = "The system of systems and its constituent systems are declared.";
    }
    // Where the systems are defined is this step's work (CR-ONT-106, 107, 108), so Context lists those rules.
    #DoneWhen dependency from stepSosContext to memo_rules_ontology::SystemDefinitionsInOnePackageRule, memo_rules_ontology::SystemUsageHasDefinitionRule, memo_rules_ontology::SystemOfSystemsUsageHasDefinitionRule;

    action stepSosUsers : MethodologyWorkflowStep {
        @MemoIdentity { :>> providedId = "STEP-SOS-02"; :>> label = "Name the users and the people around them"; }
        attribute :>> stage = WorkflowStageKind::context;
        attribute :>> level = MethodLevelKind::systemOfSystems;
        ref :>> role = systemArchitect;
        ref :>> guideViewpoint = vpSystemContext;
        attribute :>> outputKinds = ("User");
        attribute :>> objectiveDescription = "Name who uses the systems together: clinicians, patients, service staff. Stakeholders are kept apart from the users.";
        attribute :>> entryCriteria = "Nothing: start here if you know who uses it.";
        attribute :>> exitCriteria = "Each user group is named.";
    }

    action stepSosUseCases : MethodologyWorkflowStep {
        @MemoIdentity { :>> providedId = "STEP-SOS-03"; :>> label = "State the clinical use cases"; }
        attribute :>> stage = WorkflowStageKind::operational;
        attribute :>> level = MethodLevelKind::systemOfSystems;
        ref :>> role = systemArchitect;
        ref :>> guideViewpoint = vpUseCase;
        attribute :>> outputKinds = ("UseCase");
        attribute :>> objectiveDescription = "State the clinical indications and procedures the systems serve together, each as one use case.";
        attribute :>> entryCriteria = "Nothing: start here if you know the procedures.";
        attribute :>> exitCriteria = "Each clinical procedure is a use case.";
    }

    action stepSosOperational : MethodologyWorkflowStep {
        @MemoIdentity { :>> providedId = "STEP-SOS-04"; :>> label = "Analyse the clinical workflows"; }
        attribute :>> stage = WorkflowStageKind::operational;
        attribute :>> level = MethodLevelKind::systemOfSystems;
        ref :>> role = systemArchitect;
        ref :>> guideViewpoint = vpClinicalWorkflow;
        attribute :>> outputKinds = ("Workflow");
        attribute :>> objectiveDescription = "For each procedure, say who takes part, where, with what, and what they need.";
        attribute :>> entryCriteria = "A clinical use case helps; a workflow may come first.";
        attribute :>> exitCriteria = "Each clinical procedure has a workflow.";
    }

    action stepSosFunctions : MethodologyWorkflowStep {
        @MemoIdentity { :>> providedId = "STEP-SOS-05"; :>> label = "Follow the functions across the systems"; }
        attribute :>> stage = WorkflowStageKind::functional;
        attribute :>> level = MethodLevelKind::systemOfSystems;
        ref :>> role = systemArchitect;
        ref :>> guideViewpoint = vpFunctionalFlow;
        attribute :>> outputKinds = ("FunctionalFlow");
        attribute :>> objectiveDescription = "Give the system of systems one explicit parent function, then follow its responsibilities across the constituent systems in functional chains.";
        attribute :>> entryCriteria = "Clinical procedures and workflows help.";
        attribute :>> exitCriteria = "Each cross-system chain is stated.";
    }

    action stepSosArchitecture : MethodologyWorkflowStep {
        @MemoIdentity { :>> providedId = "STEP-SOS-06"; :>> label = "Define the interfaces between the systems"; }
        attribute :>> stage = WorkflowStageKind::logical;
        attribute :>> level = MethodLevelKind::systemOfSystems;
        ref :>> role = systemArchitect;
        ref :>> guideViewpoint = vpSystemDecomposition;
        attribute :>> outputKinds = ("Interface");
        attribute :>> objectiveDescription = "Give each pair of systems that exchange something an interface.";
        attribute :>> entryCriteria = "The systems are declared.";
        attribute :>> exitCriteria = "Each pair of systems that exchange something has an interface.";
    }

    action stepSosHazards : MethodologyWorkflowStep {
        @MemoIdentity { :>> providedId = "STEP-SOS-07"; :>> label = "Identify the hazards of the systems together"; }
        attribute :>> stage = WorkflowStageKind::risk;
        attribute :>> level = MethodLevelKind::systemOfSystems;
        ref :>> role = safetyEngineer;
        ref :>> guideViewpoint = vpRiskChain;
        attribute :>> inputKinds = ("OperativeScenario");
        attribute :>> outputKinds = ("Hazard");
        attribute :>> objectiveDescription = "Identify the hazards that arise only from the systems working together, and control each.";
        attribute :>> entryCriteria = "The systems and their interfaces help.";
        attribute :>> exitCriteria = "Each hazard of the combination has a control.";
    }
    #LinkedWhen dependency from stepSosHazards to memo_rules_closure::HazardMitigationRule;

    // ── One system: context and the architecture ─────────────────────────────

    action stepSysUsers : MethodologyWorkflowStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-01"; :>> label = "Name the users"; }
        attribute :>> stage = WorkflowStageKind::context;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = systemArchitect;
        ref :>> guideViewpoint = vpSystemContext;
        attribute :>> outputKinds = ("User");
        attribute :>> objectiveDescription = "Name the people who use the system, kept apart from the stakeholders who have a say in it.";
        attribute :>> entryCriteria = "Nothing: start here.";
        attribute :>> exitCriteria = "Each user group is named.";
    }

    action stepSysUseContext : MethodologyWorkflowStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-02"; :>> label = "Describe where it is used"; }
        attribute :>> stage = WorkflowStageKind::context;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = systemArchitect;
        ref :>> guideViewpoint = vpSystemContext;
        attribute :>> outputKinds = ("UseContext");
        attribute :>> objectiveDescription = "Describe the places and conditions the system is used in, and the external systems it works with.";
        attribute :>> entryCriteria = "Nothing: start here.";
        attribute :>> exitCriteria = "Each place of use is described.";
    }
    #DoneWhen dependency from stepSysUseContext to memo_rules_ontology::SystemDefinitionsInOnePackageRule, memo_rules_ontology::SystemUsageHasDefinitionRule;

    action stepSysOperational : MethodologyWorkflowStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-03"; :>> label = "State what the system is used for"; }
        attribute :>> stage = WorkflowStageKind::operational;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = systemArchitect;
        ref :>> guideViewpoint = vpUseCase;
        attribute :>> outputKinds = ("UseCase");
        attribute :>> objectiveDescription = "State each use of the system as one use case. Group use cases by including smaller ones; a use case is never a step.";
        attribute :>> entryCriteria = "Nothing: start here.";
        attribute :>> exitCriteria = "Each use of the system is a use case.";
    }

    action stepSysWorkflows : MethodologyWorkflowStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-04"; :>> label = "Analyse the work in workflows"; }
        attribute :>> stage = WorkflowStageKind::operational;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = systemArchitect;
        ref :>> guideViewpoint = vpClinicalWorkflow;
        attribute :>> outputKinds = ("Workflow");
        attribute :>> objectiveDescription = "For each body of work, say who takes part, where, with what equipment, and what they need. Steps go in scenarios.";
        attribute :>> entryCriteria = "A use case helps; the workflow may come first.";
        attribute :>> exitCriteria = "Each use case is realized by a workflow.";
    }

    action stepSysScenarios : MethodologyWorkflowStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-05"; :>> label = "Step through the work in scenarios"; }
        attribute :>> stage = WorkflowStageKind::operational;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = systemArchitect;
        ref :>> guideViewpoint = vpScenario;
        attribute :>> outputKinds = ("OperativeScenario");
        attribute :>> objectiveDescription = "Write the nominal and alternate paths through each workflow, saying who performs each step. An operational activity is realized by functions.";
        attribute :>> entryCriteria = "A workflow helps.";
        attribute :>> exitCriteria = "Each workflow has its nominal scenario.";
    }

    action stepSysFunctional : MethodologyWorkflowStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-06"; :>> label = "Name the system functions"; }
        attribute :>> stage = WorkflowStageKind::functional;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = systemArchitect;
        ref :>> guideViewpoint = vpFunctionalArchitecture;
        attribute :>> outputKinds = ("SystemFunction");
        attribute :>> objectiveDescription = "Give the system one explicit parent function, then decompose its responsibilities beneath it. Many scenario steps need the same function: link them to one.";
        attribute :>> entryCriteria = "Nothing: start here.";
        attribute :>> exitCriteria = "Each function is stated.";
    }

    action stepSysFunctionalExchanges : MethodologyWorkflowStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-07"; :>> label = "Describe what the functions exchange"; }
        attribute :>> stage = WorkflowStageKind::functional;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = systemArchitect;
        ref :>> guideViewpoint = vpFunctionalFlow;
        attribute :>> outputKinds = ("FunctionalFlow");
        attribute :>> objectiveDescription = "Connect the functions by the data, energy and material they pass to each other.";
        attribute :>> entryCriteria = "Functions exist.";
        attribute :>> exitCriteria = "Each function that needs an input has one.";
    }

    action stepSysFunctionalChains : MethodologyWorkflowStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-08"; :>> label = "Chain the functions end to end"; }
        attribute :>> stage = WorkflowStageKind::functional;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = systemArchitect;
        ref :>> guideViewpoint = vpFunctionalFlow;
        attribute :>> objectiveDescription = "A functional chain is the end-to-end path one use case needs; it sets the latency and safety budget.";
        attribute :>> entryCriteria = "Functions exist.";
        attribute :>> exitCriteria = "Each function is in a chain.";
    }
    #DoneWhen dependency from stepSysFunctionalChains to memo_rules_closure::FunctionInChainRule;

    action stepSysLogical : MethodologyWorkflowStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-09"; :>> label = "Name the logical components"; }
        attribute :>> stage = WorkflowStageKind::logical;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = systemArchitect;
        ref :>> guideViewpoint = vpLogicalArchitecture;
        attribute :>> outputKinds = ("LogicalComponent");
        attribute :>> objectiveDescription = "Divide the system into the parts it is made of, independent of technology.";
        attribute :>> entryCriteria = "Nothing: start here.";
        attribute :>> exitCriteria = "The system is divided into components.";
    }

    action stepSysComponentFunctions : MethodologyWorkflowStep {
        @MemoIdentity { :>> label = "Define component functions"; }
        attribute :>> stage = WorkflowStageKind::logical;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = systemArchitect;
        ref :>> guideViewpoint = vpLogicalArchitecture;
        attribute :>> outputKinds = ("ComponentFunction");
        attribute :>> objectiveDescription = "Describe each component's responsibilities beneath the system's parent function. Allocate each component function to exactly one software or hardware component.";
        attribute :>> entryCriteria = "A software or hardware component exists.";
        attribute :>> exitCriteria = "Each component function is allocated to one software or hardware component.";
    }
    #DoneWhen dependency from stepSysComponentFunctions to memo_rules_ontology::ComponentFunctionAllocatedRule;

    action stepSysLogicalAllocation : MethodologyWorkflowStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-10"; :>> label = "Give each function to a component"; }
        attribute :>> stage = WorkflowStageKind::logical;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = systemArchitect;
        ref :>> guideViewpoint = vpLogicalArchitecture;
        attribute :>> objectiveDescription = "Allocate each system function to the one component that performs it. A function split across two components is two functions.";
        attribute :>> entryCriteria = "Functions and components exist; either side may come first.";
        attribute :>> exitCriteria = "Every function is allocated to a component.";
    }
    #LinkedWhen dependency from stepSysLogicalAllocation to memo_rules_closure::LogicalFunctionAllocationRule;

    action stepSysLogicalInterfaces : MethodologyWorkflowStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-11"; :>> label = "Connect the components"; }
        attribute :>> stage = WorkflowStageKind::logical;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = systemArchitect;
        ref :>> guideViewpoint = vpInternalInterconnection;
        attribute :>> outputKinds = ("LogicalPort");
        attribute :>> objectiveDescription = "Give each component the ports it exposes, then connect port to port.";
        attribute :>> entryCriteria = "Components exist.";
        attribute :>> exitCriteria = "Every connection goes port to port.";
    }

    action stepSysLogicalInteraction : MethodologyWorkflowStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-12"; :>> label = "Describe how they interact"; }
        attribute :>> stage = WorkflowStageKind::logical;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = systemArchitect;
        ref :>> guideViewpoint = vpSequenceInteraction;
        attribute :>> outputKinds = ("LogicalExchangeItem");
        attribute :>> objectiveDescription = "Show, scenario by scenario, the messages the components send each other.";
        attribute :>> entryCriteria = "Components and their connections exist.";
        attribute :>> exitCriteria = "Each exchange carries a named item.";
    }

    action stepSysLogicalSegregation : MethodologyWorkflowStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-13"; :>> label = "Mark segregation for risk control"; }
        attribute :>> stage = WorkflowStageKind::logical;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = systemArchitect;
        ref :>> guideViewpoint = vpLogicalArchitecture;
        attribute :>> outputKinds = ("IsolationBoundary");
        attribute :>> objectiveDescription = "Where a risk control relies on separation, draw the boundary that keeps the parts apart.";
        attribute :>> entryCriteria = "Only if Safety and risk needs it.";
        attribute :>> exitCriteria = "Each segregation a control relies on is drawn.";
    }

    action stepSysSoftware : MethodologyWorkflowStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-14"; :>> label = "Realize the components in software"; }
        attribute :>> stage = WorkflowStageKind::implementation;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = softwareArchitect;
        ref :>> guideViewpoint = vpSoftwareComponents;
        attribute :>> outputKinds = ("SoftwareSystem");
        attribute :>> objectiveDescription = "Declare the software and the components it is made of.";
        attribute :>> entryCriteria = "Nothing: start here if the software exists.";
        attribute :>> exitCriteria = "The software is declared.";
    }
    // A logical component realized by something built (CR-ONT-112) is the link Implementation makes, so it lists the rule.
    #LinkedWhen dependency from stepSysSoftware to memo_rules_ontology::LogicalComponentRealizedRule;

    action stepSysHardware : MethodologyWorkflowStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-15"; :>> label = "Realize the components in hardware"; }
        attribute :>> stage = WorkflowStageKind::implementation;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = hardwareEngineer;
        ref :>> guideViewpoint = vpHardwareArchitecture;
        attribute :>> outputKinds = ("PhysicalAssembly");
        attribute :>> objectiveDescription = "Declare the hardware assemblies, from the catalog where they are supplied.";
        attribute :>> entryCriteria = "Nothing: start here if the hardware exists.";
        attribute :>> exitCriteria = "The hardware assemblies are declared.";
    }
    #LinkedWhen dependency from stepSysHardware to memo_rules_ontology::LogicalComponentRealizedRule;

    action stepSysUserInterface : MethodologyWorkflowStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-16"; :>> label = "Lay out the user interface"; }
        attribute :>> stage = WorkflowStageKind::implementation;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = usabilityEngineer;
        ref :>> guideViewpoint = vpUILayout;
        attribute :>> outputKinds = ("UserInterface");
        attribute :>> objectiveDescription = "Declare the user interface and lay out its screens.";
        attribute :>> entryCriteria = "Nothing: start here if the screens exist.";
        attribute :>> exitCriteria = "The user interface is declared.";
    }

    action stepSysDeployment : MethodologyWorkflowStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-17"; :>> label = "Deploy the software onto its hardware"; }
        attribute :>> stage = WorkflowStageKind::realization;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = softwareArchitect;
        ref :>> guideViewpoint = vpNetworkDeployment;
        attribute :>> outputKinds = ("SoftwareDeploymentUnit");
        attribute :>> objectiveDescription = "Say which software runs on which processing node.";
        attribute :>> entryCriteria = "Software and hardware help.";
        attribute :>> exitCriteria = "Each deployment unit is placed.";
    }
    // What deploys on, packages in and runs on (CR-ONT-113, 114, 115) is this step's work, so Realization lists those rules.
    #DoneWhen dependency from stepSysDeployment to memo_rules_ontology::DeploymentUnitDeployedRule;
    #LinkedWhen dependency from stepSysDeployment to memo_rules_ontology::SoftwareModuleBuiltRule, memo_rules_ontology::ExecutionPlatformPlacedRule;

    action stepSysAssembly : MethodologyWorkflowStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-18"; :>> label = "Place the processing nodes"; }
        attribute :>> stage = WorkflowStageKind::realization;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = hardwareEngineer;
        ref :>> guideViewpoint = vpPhysicalArchitecture;
        attribute :>> outputKinds = ("ProcessingNode");
        attribute :>> objectiveDescription = "Declare the processing nodes the device is assembled from and how they are connected.";
        attribute :>> entryCriteria = "Hardware helps.";
        attribute :>> exitCriteria = "Each processing node is declared.";
    }

    // ── One system: the assurance disciplines ────────────────────────────────

    action stepSysNeeds : MethodologyWorkflowStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-19"; :>> label = "State the user needs"; }
        attribute :>> stage = WorkflowStageKind::requirements;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = systemArchitect;
        ref :>> guideViewpoint = vpRequirementsTraceability;
        attribute :>> outputKinds = ("Need");
        attribute :>> objectiveDescription = "State what the users need, each naming who needs it. Imported needs keep their source.";
        attribute :>> entryCriteria = "Nothing: start here, or import.";
        attribute :>> exitCriteria = "Each need names its user.";
    }
    #DoneWhen dependency from stepSysNeeds to memo_rules_closure::UserNeedIdentifiesUserRule;

    action stepSysRequirements : MethodologyWorkflowStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-20"; :>> label = "Write the requirements"; }
        attribute :>> stage = WorkflowStageKind::requirements;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = systemArchitect;
        ref :>> guideViewpoint = vpRequirementsTraceability;
        attribute :>> outputKinds = ("Requirement");
        attribute :>> objectiveDescription = "Write what the device must do, each derived from a need and satisfied by the design.";
        attribute :>> entryCriteria = "Nothing: start here, or import.";
        attribute :>> exitCriteria = "The requirements are written.";
    }

    action stepSysRisk : MethodologyWorkflowStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-21"; :>> label = "Identify the hazards"; }
        attribute :>> stage = WorkflowStageKind::risk;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = safetyEngineer;
        ref :>> guideViewpoint = vpRiskChain;
        attribute :>> inputKinds = ("OperativeScenario");
        attribute :>> outputKinds = ("Hazard");
        attribute :>> objectiveDescription = "Imported or found here, each hazard needs the scenario it arises in. Walk a scenario task by task and ask what could hurt the patient, the operator or a bystander.";
        attribute :>> entryCriteria = "Nothing: start here, or import a hazard list.";
        attribute :>> exitCriteria = "Each hazard has its scenario.";
    }

    action stepSysHarm : MethodologyWorkflowStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-22"; :>> label = "Describe how harm happens"; }
        attribute :>> stage = WorkflowStageKind::risk;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = safetyEngineer;
        ref :>> guideViewpoint = vpRiskChain;
        attribute :>> outputKinds = ("HazardousSituation", "Harm");
        attribute :>> objectiveDescription = "For each hazard, the hazardous situation it leads to and the harm that can follow.";
        attribute :>> entryCriteria = "Hazards exist.";
        attribute :>> exitCriteria = "Each hazard has its hazardous situation.";
    }
    #DoneWhen dependency from stepSysHarm to memo_rules_closure::HazardHasSituationRule;

    action stepSysRiskEstimate : MethodologyWorkflowStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-23"; :>> label = "Estimate the risk"; }
        attribute :>> stage = WorkflowStageKind::risk;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = safetyEngineer;
        ref :>> guideViewpoint = vpRiskChain;
        attribute :>> outputKinds = ("Risk");
        attribute :>> objectiveDescription = "Estimate the probability and severity of each harm against the risk matrix.";
        attribute :>> entryCriteria = "Hazardous situations exist.";
        attribute :>> exitCriteria = "Each risk is estimated.";
    }
    #DoneWhen dependency from stepSysRiskEstimate to memo_rules_closure::RiskEstimateRule;

    action stepSysRiskControls : MethodologyWorkflowStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-24"; :>> label = "Decide the controls"; }
        attribute :>> stage = WorkflowStageKind::risk;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = safetyEngineer;
        ref :>> guideViewpoint = vpRiskChain;
        attribute :>> outputKinds = ("RiskControlMeasure");
        attribute :>> objectiveDescription = "Decide how each hazard is controlled: by design, by protection, or by information. A control is placed in the design by the team that owns it.";
        attribute :>> entryCriteria = "Hazards exist.";
        attribute :>> exitCriteria = "Each hazard has a control.";
    }
    #LinkedWhen dependency from stepSysRiskControls to memo_rules_closure::HazardMitigationRule;

    action stepSysResidualRisk : MethodologyWorkflowStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-25"; :>> label = "Evaluate residual risk"; }
        attribute :>> stage = WorkflowStageKind::risk;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = safetyEngineer;
        ref :>> guideViewpoint = vpRiskChain;
        attribute :>> outputKinds = ("ResidualRisk");
        attribute :>> objectiveDescription = "Estimate what is left after the controls, and judge whether it is acceptable.";
        attribute :>> entryCriteria = "Controls exist.";
        attribute :>> exitCriteria = "Each residual risk is evaluated.";
    }
    #DoneWhen dependency from stepSysResidualRisk to memo_rules_closure::ResidualRiskEvaluatedRule;

    action stepSysAssets : MethodologyWorkflowStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-26"; :>> label = "Identify what can be attacked"; }
        attribute :>> stage = WorkflowStageKind::security;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = securityEngineer;
        ref :>> guideViewpoint = vpCybersecurity;
        attribute :>> outputKinds = ("CybersecurityAsset");
        attribute :>> objectiveDescription = "Name the assets worth protecting: data, functions and the interfaces that expose them.";
        attribute :>> entryCriteria = "Nothing: start here.";
        attribute :>> exitCriteria = "Each asset is named.";
    }

    action stepSysSecurity : MethodologyWorkflowStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-27"; :>> label = "Identify the threats"; }
        attribute :>> stage = WorkflowStageKind::security;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = securityEngineer;
        ref :>> guideViewpoint = vpCybersecurity;
        attribute :>> outputKinds = ("Threat");
        attribute :>> objectiveDescription = "For each asset, the threats to it.";
        attribute :>> entryCriteria = "Assets help.";
        attribute :>> exitCriteria = "Each asset has its threats.";
    }
    #DoneWhen dependency from stepSysSecurity to memo_rules_closure::AssetThreatLinkRule, memo_rules_closure::VulnerabilityAssessedRule, memo_rules_closure::VulnerabilityDecisionReasonRule;

    action stepSysThreatMitigation : MethodologyWorkflowStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-28"; :>> label = "Mitigate the threats"; }
        attribute :>> stage = WorkflowStageKind::security;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = securityEngineer;
        ref :>> guideViewpoint = vpCybersecurity;
        attribute :>> outputKinds = ("CyberMitigation");
        attribute :>> objectiveDescription = "State how each threat is mitigated, and where in the design the mitigation lives.";
        attribute :>> entryCriteria = "Threats exist.";
        attribute :>> exitCriteria = "Each threat is mitigated.";
    }
    #LinkedWhen dependency from stepSysThreatMitigation to memo_rules_closure::ThreatMitigationRule;

    action stepSysUseEnvironment : MethodologyWorkflowStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-29"; :>> label = "Describe the use environment"; }
        attribute :>> stage = WorkflowStageKind::humanFactors;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = usabilityEngineer;
        ref :>> guideViewpoint = vpHumanFactors;
        attribute :>> outputKinds = ("UseEnvironment");
        attribute :>> objectiveDescription = "Describe the conditions people use the device in: light, noise, interruptions, what they wear.";
        attribute :>> entryCriteria = "Nothing: start here.";
        attribute :>> exitCriteria = "Each use environment is described.";
    }

    action stepSysHumanFactors : MethodologyWorkflowStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-30"; :>> label = "Identify the use errors"; }
        attribute :>> stage = WorkflowStageKind::humanFactors;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = usabilityEngineer;
        ref :>> guideViewpoint = vpHumanFactors;
        attribute :>> outputKinds = ("UseError");
        attribute :>> objectiveDescription = "Walk the operational tasks for the use errors people could make, starting with the known use problems.";
        attribute :>> entryCriteria = "Workflows and scenarios help.";
        attribute :>> exitCriteria = "Each known use problem is a use error.";
    }

    action stepSysVerification : MethodologyWorkflowStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-31"; :>> label = "Write the verification cases"; }
        attribute :>> stage = WorkflowStageKind::verificationStage;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = verificationEngineer;
        ref :>> guideViewpoint = vpVerificationCoverage;
        attribute :>> outputKinds = ("VerificationCase");
        attribute :>> objectiveDescription = "Write how each requirement and control is verified, and by which method.";
        attribute :>> entryCriteria = "Nothing: start here, or import.";
        attribute :>> exitCriteria = "Each case states its method.";
    }
    #DoneWhen dependency from stepSysVerification to memo_rules_closure::VerificationCaseMethodRule;

    action stepSysVerificationTargets : MethodologyWorkflowStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-32"; :>> label = "Give each case what it verifies"; }
        attribute :>> stage = WorkflowStageKind::verificationStage;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = verificationEngineer;
        ref :>> guideViewpoint = vpVerificationCoverage;
        attribute :>> objectiveDescription = "Link each case to the requirements, functions, interfaces and controls it verifies.";
        attribute :>> entryCriteria = "Cases exist; what they verify may come later.";
        attribute :>> exitCriteria = "Each verification case has a target.";
    }
    #LinkedWhen dependency from stepSysVerificationTargets to memo_rules_closure::VerificationCaseTargetRule;

    action stepSysControlVerification : MethodologyWorkflowStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-33"; :>> label = "Verify the risk controls"; }
        attribute :>> stage = WorkflowStageKind::verificationStage;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = verificationEngineer;
        ref :>> guideViewpoint = vpVerificationCoverage;
        attribute :>> objectiveDescription = "Every risk control is verified for its implementation and its effectiveness.";
        attribute :>> entryCriteria = "Controls exist.";
        attribute :>> exitCriteria = "Each risk control is verified.";
    }
    #LinkedWhen dependency from stepSysControlVerification to memo_rules_closure::RiskControlVerificationRule;

    action stepSysValidation : MethodologyWorkflowStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-34"; :>> label = "Validate the use"; }
        attribute :>> stage = WorkflowStageKind::verificationStage;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = verificationEngineer;
        ref :>> guideViewpoint = vpValidationCoverage;
        attribute :>> outputKinds = ("ValidationCase");
        attribute :>> objectiveDescription = "Show that the device meets the users' needs in its intended use.";
        attribute :>> entryCriteria = "Needs and use cases help.";
        attribute :>> exitCriteria = "Each user need is validated.";
    }

    action stepSysRelease : MethodologyWorkflowStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-35"; :>> label = "Record a release"; }
        attribute :>> stage = WorkflowStageKind::release;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = regulatoryEngineer;
        attribute :>> outputKinds = ("ReleaseRecord");
        attribute :>> objectiveDescription = "Release the system: its part number, revision and the commit it was built from.";
        attribute :>> entryCriteria = "The system is verified.";
        attribute :>> exitCriteria = "The release has a record.";
    }

    // Recommended order, within a level: which step feeds which. It never holds a step back.
    first stepSosContext then stepSosUsers;
    first stepSosUsers then stepSosUseCases;
    first stepSosUseCases then stepSosOperational;
    first stepSosOperational then stepSosFunctions;
    first stepSosFunctions then stepSosArchitecture;
    first stepSosArchitecture then stepSosHazards;

    first stepSysUsers then stepSysUseContext;
    first stepSysUseContext then stepSysOperational;
    first stepSysOperational then stepSysWorkflows;
    first stepSysWorkflows then stepSysScenarios;
    first stepSysScenarios then stepSysFunctional;
    first stepSysFunctional then stepSysFunctionalExchanges;
    first stepSysFunctionalExchanges then stepSysFunctionalChains;
    first stepSysFunctional then stepSysLogical;
    first stepSysLogical then stepSysComponentFunctions;
    first stepSysComponentFunctions then stepSysLogicalAllocation;
    first stepSysLogicalAllocation then stepSysLogicalInterfaces;
    first stepSysLogicalInterfaces then stepSysLogicalInteraction;
    first stepSysLogicalInteraction then stepSysLogicalSegregation;
    first stepSysLogical then stepSysSoftware;
    first stepSysLogical then stepSysHardware;
    first stepSysSoftware then stepSysUserInterface;
    first stepSysSoftware then stepSysDeployment;
    first stepSysHardware then stepSysAssembly;
    first stepSysOperational then stepSysNeeds;
    first stepSysNeeds then stepSysRequirements;
    first stepSysScenarios then stepSysRisk;
    first stepSysRisk then stepSysHarm;
    first stepSysHarm then stepSysRiskEstimate;
    first stepSysRiskEstimate then stepSysRiskControls;
    first stepSysRiskControls then stepSysResidualRisk;
    first stepSysFunctional then stepSysAssets;
    first stepSysAssets then stepSysSecurity;
    first stepSysSecurity then stepSysThreatMitigation;
    first stepSysUseContext then stepSysUseEnvironment;
    first stepSysUseEnvironment then stepSysHumanFactors;
    first stepSysRequirements then stepSysVerification;
    first stepSysVerification then stepSysVerificationTargets;
    first stepSysRiskControls then stepSysControlVerification;
    first stepSysNeeds then stepSysValidation;
    first stepSysVerification then stepSysRelease;

    part gateLightComplete : QualityGate {
        @MemoIdentity { :>> providedId = "GATE-001"; :>> label = "LightMethodReady"; }
        attribute :>> gateStage = WorkflowStageKind::verificationStage;
        attribute :>> passCriteria = "Core traceability, risk, verification, and RMF view support are present.";
    }

    // A project binding is project content: it lives in the project's own
    // `model/methodology/project.sysml` and references its methodology with a
    // typed SysML reference.

    part rmpDoc : DhfDocumentBinding {
        @MemoIdentity { :>> providedId = "DHF-001"; :>> label = "RiskManagementPlan"; }
        attribute :>> documentTitle = "Risk Management Plan";
        attribute :>> groupLabel = "Risk Management";
        attribute :>> templateId = "iso-14971/rmp";
        attribute :>> viewKind = "RMF";
        attribute :>> regulatoryReference = "ISO 14971";
        attribute :>> lifecycleStage = WorkflowStageKind::risk;
        attribute :>> required = true;
    }

    part harDoc : DhfDocumentBinding {
        @MemoIdentity { :>> providedId = "DHF-002"; :>> label = "HazardAnalysisReport"; }
        attribute :>> documentTitle = "Hazard Analysis Report";
        attribute :>> groupLabel = "Risk Management";
        attribute :>> templateId = "iso-14971/har";
        attribute :>> viewKind = "RMF";
        attribute :>> regulatoryReference = "ISO 14971";
        attribute :>> lifecycleStage = WorkflowStageKind::risk;
        attribute :>> required = true;
    }

    part sadDoc : DhfDocumentBinding {
        @MemoIdentity { :>> providedId = "DHF-003"; :>> label = "SoftwareArchitectureDescription"; }
        attribute :>> documentTitle = "Software Architecture Description";
        attribute :>> groupLabel = "Software";
        attribute :>> templateId = "iec-62304/sad";
        attribute :>> viewKind = "ArchitectureDescription";
        attribute :>> regulatoryReference = "IEC 62304";
        attribute :>> lifecycleStage = WorkflowStageKind::architecture;
        attribute :>> required = true;
    }

    part threatModelDoc : DhfDocumentBinding {
        @MemoIdentity { :>> providedId = "DHF-004"; :>> label = "CybersecurityThreatModel"; }
        attribute :>> documentTitle = "Threat Model";
        attribute :>> groupLabel = "Cybersecurity";
        attribute :>> templateId = "fda-cybersecurity/threat-model";
        attribute :>> viewKind = "ThreatModel";
        attribute :>> regulatoryReference = "FDA Cybersecurity Guidance";
        attribute :>> lifecycleStage = WorkflowStageKind::risk;
        attribute :>> required = true;
    }

    part vvPlanDoc : DhfDocumentBinding {
        @MemoIdentity { :>> providedId = "DHF-005"; :>> label = "VerificationValidationPlan"; }
        attribute :>> documentTitle = "V&V Plan";
        attribute :>> groupLabel = "Verification & Validation";
        attribute :>> templateId = "21cfr820/vv-plan";
        attribute :>> viewKind = "VV";
        attribute :>> regulatoryReference = "21 CFR 820.10(c)";
        attribute :>> lifecycleStage = WorkflowStageKind::verificationStage;
        attribute :>> required = true;
    }
}
