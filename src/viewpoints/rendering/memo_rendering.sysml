// Architecture-layer rendering and Model Explorer taxonomy.
//
// How MEMO's own kinds are grouped and presented is ontology metadata, not an
// application setting, so it is SysML here and the ontology carries its own
// taxonomy wherever it is resolved.
//
// The colours are the v12 Visual Map palette. They are the ontology's authored
// default; an application may theme over them, and need not supply them for the
// model to be complete.
package memo_viewpoints_rendering {
    private import ScalarValues::*;

    private import memo_core_common::*;
    private import memo_viewpoints_definitions_layout::MemoLayoutLineStyle;

    // The presentation identity of one architecture layer.
    part def LayerRendering :> MemoPart {
        @MemoIdentity { :>> label = "Layer rendering"; }
        attribute layerId : String;
        attribute layerLabel : String;
        attribute layerColor : String;
    }

    // Where a source namespace's kinds appear in the Model Explorer tree.
    // `sourceNamespace` names the ontology namespace or kind group the
    // classification applies to; `explorerDomain` and `explorerGroup` name its
    // place in MEMO's V-model taxonomy.
    part def ExplorerClassification :> MemoPart {
        @MemoIdentity { :>> label = "Explorer classification"; }
        attribute sourceNamespace : String;
        attribute explorerDomain : String;
        attribute explorerGroup : String;
    }

    // The colour every view and every application draws one kind of element in.
    //
    // A kind with no `KindRendering` of its own takes its supertype's, so colouring a family's
    // root colours the family. `kindName` is the definition's declared name; a test checks each
    // one names a declared kind. A project may declare its own to recolour a kind. A view's
    // authored legend still decides colour on that view.
    part def KindRendering :> MemoPart {
        @MemoIdentity { :>> label = "Kind rendering"; }
        attribute kindName : String;
        attribute kindColor : String;
    }

    // The display identity of one enumeration value.
    //
    // `enumValue` is the FULLY QUALIFIED value as the model stores it
    // ("StatusKind::tbd"), which is the only spelling that identifies a member
    // unambiguously. A consumer matches on that and reads the label; it must
    // never parse the string, because a suffix test like `endsWith("resolved")`
    // silently mismatches the moment a member is renamed or a new member ends
    // in the same word.
    //
    // Labels live here rather than in an application for the same reason layer
    // colours do: a consumer that received the ontology without them would
    // render different text for the same model. The static HTML export, the DHF
    // workbench and a report generator all resolve the same label from here.
    part def EnumRendering :> MemoPart {
        @MemoIdentity { :>> label = "Enum rendering"; }
        attribute enumValue : String;
        attribute label : String;
        attribute shortLabel : String[0..1];
        attribute enumColor : String[0..1];
    }

    /** Where an optional part image renders inside its diagram box. */
    enum def ImagePlacementKind {
        enum icon;
        enum header;
        enum cover;
    }

    /**
     * Reusable named colour and line style that can be instantiated in a model
     * and linked to parts, ports, or connectors via `@MemoStyle`.
     */
    part def ColorStyle :> MemoPart {
        @MemoIdentity { :>> label = "Color style"; }
        attribute fillColor : String[0..1];
        attribute borderColor : String[0..1];
        attribute lineColor : String[0..1];
        attribute textColor : String[0..1];
        attribute lineStyle : MemoLayoutLineStyle[0..1];
    }

    /**
     * Optional visual appearance attached to a part, port, or connector/interface.
     * Links a reusable `ColorStyle` and/or an optional image without polluting
     * the domain definition with presentation attributes.
     */
    metadata def MemoStyle {
        ref style : ColorStyle[0..1];
        attribute image : String[0..1];
        attribute imagePlacement : ImagePlacementKind[0..1];
    }

    part layerOperationalRendering : LayerRendering {
        @MemoIdentity { :>> providedId = "LAYER-OPERATIONAL"; :>> label = "OperationalLayerRendering"; }
        attribute :>> layerId = "operational";
        attribute :>> layerLabel = "Operational";
        attribute :>> layerColor = "#0F766E";
    }

    part layerBehavioralRendering : LayerRendering {
        @MemoIdentity { :>> providedId = "LAYER-BEHAVIORAL"; :>> label = "BehavioralLayerRendering"; }
        attribute :>> layerId = "behavioral";
        attribute :>> layerLabel = "Behavioral";
        attribute :>> layerColor = "#EA580C";
    }

    part layerFunctionalRendering : LayerRendering {
        @MemoIdentity { :>> providedId = "LAYER-FUNCTIONAL"; :>> label = "FunctionalLayerRendering"; }
        attribute :>> layerId = "functional";
        attribute :>> layerLabel = "Functional";
        attribute :>> layerColor = "#EA580C";
    }

    part layerLogicalRendering : LayerRendering {
        @MemoIdentity { :>> providedId = "LAYER-LOGICAL"; :>> label = "LogicalLayerRendering"; }
        attribute :>> layerId = "logical";
        attribute :>> layerLabel = "Logical";
        attribute :>> layerColor = "#7C3AED";
    }

    part layerSoftwareRendering : LayerRendering {
        @MemoIdentity { :>> providedId = "LAYER-SOFTWARE"; :>> label = "SoftwareLayerRendering"; }
        attribute :>> layerId = "software";
        attribute :>> layerLabel = "Software";
        attribute :>> layerColor = "#D97706";
    }

    part layerSoftwareExtensionRendering : LayerRendering {
        @MemoIdentity { :>> providedId = "LAYER-SOFTWARE-EXTENSION"; :>> label = "Software Extension (ROS)LayerRendering"; }
        attribute :>> layerId = "software-extension";
        attribute :>> layerLabel = "Software Extension (ROS)";
        attribute :>> layerColor = "#D97706";
    }

    part layerHardwareRendering : LayerRendering {
        @MemoIdentity { :>> providedId = "LAYER-HARDWARE"; :>> label = "HardwareLayerRendering"; }
        attribute :>> layerId = "hardware";
        attribute :>> layerLabel = "Hardware";
        attribute :>> layerColor = "#475569";
    }

    part layerSafetyRendering : LayerRendering {
        @MemoIdentity { :>> providedId = "LAYER-SAFETY"; :>> label = "SafetyLayerRendering"; }
        attribute :>> layerId = "safety";
        attribute :>> layerLabel = "Safety";
        attribute :>> layerColor = "#DC2626";
    }

    part layerSecurityRendering : LayerRendering {
        @MemoIdentity { :>> providedId = "LAYER-SECURITY"; :>> label = "SecurityLayerRendering"; }
        attribute :>> layerId = "security";
        attribute :>> layerLabel = "Security";
        attribute :>> layerColor = "#1F2937";
    }

    part layerPrivacyRendering : LayerRendering {
        @MemoIdentity { :>> providedId = "LAYER-PRIVACY"; :>> label = "PrivacyLayerRendering"; }
        attribute :>> layerId = "privacy";
        attribute :>> layerLabel = "Privacy";
        attribute :>> layerColor = "#1F2937";
    }

    part layerVerificationRendering : LayerRendering {
        @MemoIdentity { :>> providedId = "LAYER-VERIFICATION"; :>> label = "VerificationLayerRendering"; }
        attribute :>> layerId = "verification";
        attribute :>> layerLabel = "Verification";
        attribute :>> layerColor = "#16A34A";
    }

    part explorerActivitiesClassification : ExplorerClassification {
        @MemoIdentity { :>> providedId = "EXPL-001"; :>> label = "activitiesExplorerClassification"; }
        attribute :>> sourceNamespace = "activities";
        attribute :>> explorerDomain = "architecture";
        attribute :>> explorerGroup = "operational";
    }

    part explorerContextClassification : ExplorerClassification {
        @MemoIdentity { :>> providedId = "EXPL-002"; :>> label = "contextExplorerClassification"; }
        attribute :>> sourceNamespace = "context";
        attribute :>> explorerDomain = "architecture";
        attribute :>> explorerGroup = "operational";
    }

    part explorerActorsClassification : ExplorerClassification {
        @MemoIdentity { :>> providedId = "EXPL-003"; :>> label = "actorsExplorerClassification"; }
        attribute :>> sourceNamespace = "actors";
        attribute :>> explorerDomain = "architecture";
        attribute :>> explorerGroup = "operational";
    }

    part explorerUseContextClassification : ExplorerClassification {
        @MemoIdentity { :>> providedId = "EXPL-004"; :>> label = "use_contextExplorerClassification"; }
        attribute :>> sourceNamespace = "use_context";
        attribute :>> explorerDomain = "architecture";
        attribute :>> explorerGroup = "operational";
    }

    part explorerWorkflowsClassification : ExplorerClassification {
        @MemoIdentity { :>> providedId = "EXPL-005"; :>> label = "workflowsExplorerClassification"; }
        attribute :>> sourceNamespace = "workflows";
        attribute :>> explorerDomain = "architecture";
        attribute :>> explorerGroup = "operational";
    }

    part explorerScenariosClassification : ExplorerClassification {
        @MemoIdentity { :>> providedId = "EXPL-006"; :>> label = "scenariosExplorerClassification"; }
        attribute :>> sourceNamespace = "scenarios";
        attribute :>> explorerDomain = "architecture";
        attribute :>> explorerGroup = "operational";
    }

    part explorerUseCasesClassification : ExplorerClassification {
        @MemoIdentity { :>> providedId = "EXPL-007"; :>> label = "use_casesExplorerClassification"; }
        attribute :>> sourceNamespace = "use_cases";
        attribute :>> explorerDomain = "architecture";
        attribute :>> explorerGroup = "operational";
    }

    part explorerInteractionClassification : ExplorerClassification {
        @MemoIdentity { :>> providedId = "EXPL-008"; :>> label = "interactionExplorerClassification"; }
        attribute :>> sourceNamespace = "interaction";
        attribute :>> explorerDomain = "architecture";
        attribute :>> explorerGroup = "operational";
    }

    part explorerOperationalClassification : ExplorerClassification {
        @MemoIdentity { :>> providedId = "EXPL-009"; :>> label = "operationalExplorerClassification"; }
        attribute :>> sourceNamespace = "operational";
        attribute :>> explorerDomain = "architecture";
        attribute :>> explorerGroup = "operational";
    }

    part explorerFunctionsClassification : ExplorerClassification {
        @MemoIdentity { :>> providedId = "EXPL-010"; :>> label = "functionsExplorerClassification"; }
        attribute :>> sourceNamespace = "functions";
        attribute :>> explorerDomain = "architecture";
        attribute :>> explorerGroup = "functional";
    }

    part explorerBehaviorClassification : ExplorerClassification {
        @MemoIdentity { :>> providedId = "EXPL-011"; :>> label = "behaviorExplorerClassification"; }
        attribute :>> sourceNamespace = "behavior";
        attribute :>> explorerDomain = "architecture";
        attribute :>> explorerGroup = "functional";
    }

    part explorerConstraintsClassification : ExplorerClassification {
        @MemoIdentity { :>> providedId = "EXPL-012"; :>> label = "constraintsExplorerClassification"; }
        attribute :>> sourceNamespace = "constraints";
        attribute :>> explorerDomain = "architecture";
        attribute :>> explorerGroup = "functional";
    }

    part explorerLogicalStructureClassification : ExplorerClassification {
        @MemoIdentity { :>> providedId = "EXPL-013"; :>> label = "logical_structureExplorerClassification"; }
        attribute :>> sourceNamespace = "logical_structure";
        attribute :>> explorerDomain = "architecture";
        attribute :>> explorerGroup = "logical";
    }

    part explorerInterfacesClassification : ExplorerClassification {
        @MemoIdentity { :>> providedId = "EXPL-014"; :>> label = "interfacesExplorerClassification"; }
        attribute :>> sourceNamespace = "interfaces";
        attribute :>> explorerDomain = "architecture";
        attribute :>> explorerGroup = "logical";
    }

    part explorerHardwareStructureClassification : ExplorerClassification {
        @MemoIdentity { :>> providedId = "EXPL-015"; :>> label = "hardware_structureExplorerClassification"; }
        attribute :>> sourceNamespace = "hardware_structure";
        attribute :>> explorerDomain = "architecture";
        attribute :>> explorerGroup = "implementation";
    }

    part explorerImplementationClassification : ExplorerClassification {
        @MemoIdentity { :>> providedId = "EXPL-016"; :>> label = "implementationExplorerClassification"; }
        attribute :>> sourceNamespace = "implementation";
        attribute :>> explorerDomain = "architecture";
        attribute :>> explorerGroup = "implementation";
    }

    part explorerSoftwareStructureClassification : ExplorerClassification {
        @MemoIdentity { :>> providedId = "EXPL-017"; :>> label = "software_structureExplorerClassification"; }
        attribute :>> sourceNamespace = "software_structure";
        attribute :>> explorerDomain = "architecture";
        attribute :>> explorerGroup = "implementation";
    }

    part explorerSoftwareRuntimeClassification : ExplorerClassification {
        @MemoIdentity { :>> providedId = "EXPL-018"; :>> label = "software_runtimeExplorerClassification"; }
        attribute :>> sourceNamespace = "software_runtime";
        attribute :>> explorerDomain = "architecture";
        attribute :>> explorerGroup = "implementation";
    }

    part explorerPhysicalClassification : ExplorerClassification {
        @MemoIdentity { :>> providedId = "EXPL-019"; :>> label = "physicalExplorerClassification"; }
        attribute :>> sourceNamespace = "physical";
        attribute :>> explorerDomain = "architecture";
        attribute :>> explorerGroup = "realization";
    }

    part explorerDeploymentClassification : ExplorerClassification {
        @MemoIdentity { :>> providedId = "EXPL-020"; :>> label = "deploymentExplorerClassification"; }
        attribute :>> sourceNamespace = "deployment";
        attribute :>> explorerDomain = "architecture";
        attribute :>> explorerGroup = "realization";
    }

    part explorerNeedsClassification : ExplorerClassification {
        @MemoIdentity { :>> providedId = "EXPL-021"; :>> label = "needsExplorerClassification"; }
        attribute :>> sourceNamespace = "needs";
        attribute :>> explorerDomain = "assurance";
        attribute :>> explorerGroup = "requirements";
    }

    part explorerRequirementsClassification : ExplorerClassification {
        @MemoIdentity { :>> providedId = "EXPL-022"; :>> label = "requirementsExplorerClassification"; }
        attribute :>> sourceNamespace = "requirements";
        attribute :>> explorerDomain = "assurance";
        attribute :>> explorerGroup = "requirements";
    }

    part explorerSafetyClassification : ExplorerClassification {
        @MemoIdentity { :>> providedId = "EXPL-023"; :>> label = "safetyExplorerClassification"; }
        attribute :>> sourceNamespace = "safety";
        attribute :>> explorerDomain = "assurance";
        attribute :>> explorerGroup = "safety-risk";
    }

    part explorerSafetyAnalysisClassification : ExplorerClassification {
        @MemoIdentity { :>> providedId = "EXPL-024"; :>> label = "safety_analysisExplorerClassification"; }
        attribute :>> sourceNamespace = "safety_analysis";
        attribute :>> explorerDomain = "assurance";
        attribute :>> explorerGroup = "safety-risk";
    }

    part explorerCybersecurityClassification : ExplorerClassification {
        @MemoIdentity { :>> providedId = "EXPL-025"; :>> label = "cybersecurityExplorerClassification"; }
        attribute :>> sourceNamespace = "cybersecurity";
        attribute :>> explorerDomain = "assurance";
        attribute :>> explorerGroup = "cybersecurity";
    }

    part explorerHumanFactorsClassification : ExplorerClassification {
        @MemoIdentity { :>> providedId = "EXPL-026"; :>> label = "human_factorsExplorerClassification"; }
        attribute :>> sourceNamespace = "human_factors";
        attribute :>> explorerDomain = "assurance";
        attribute :>> explorerGroup = "human-factors";
    }

    part explorerVerificationClassification : ExplorerClassification {
        @MemoIdentity { :>> providedId = "EXPL-027"; :>> label = "verificationExplorerClassification"; }
        attribute :>> sourceNamespace = "verification";
        attribute :>> explorerDomain = "assurance";
        attribute :>> explorerGroup = "verification-validation";
    }

    part explorerCoreClassification : ExplorerClassification {
        @MemoIdentity { :>> providedId = "EXPL-028"; :>> label = "coreExplorerClassification"; }
        attribute :>> sourceNamespace = "core";
        attribute :>> explorerDomain = "assurance";
        attribute :>> explorerGroup = "evidence";
    }

    part explorerMethodologyClassification : ExplorerClassification {
        @MemoIdentity { :>> providedId = "EXPL-029"; :>> label = "methodologyExplorerClassification"; }
        attribute :>> sourceNamespace = "methodology";
        attribute :>> explorerDomain = "methodology";
        attribute :>> explorerGroup = "methodology";
    }

    // A group name is only unique inside its layer: `core` is the controlled artifacts' evidence
    // under artifacts/ and the method's own definitions (the model binding, a methodology, a rule
    // policy) under methodology/. A source namespace written `layer/group` is that layer's group.
    part explorerMethodologyCoreClassification : ExplorerClassification {
        @MemoIdentity { :>> providedId = "EXPL-030"; :>> label = "methodologyCoreExplorerClassification"; }
        attribute :>> sourceNamespace = "methodology/core";
        attribute :>> explorerDomain = "methodology";
        attribute :>> explorerGroup = "methodology";
    }

    // ── Enumeration labels ───────────────────────────────────────
    // Seeded with the three status enums. `StatusKind` is the standard
    // ModelingMetadata one and is seeded first because its members are
    // abbreviations no reader expands on sight; it tracks whether a
    // question about an element is settled, which is orthogonal to
    // `ElementStatusKind` tracking where the element sits in its
    // controlled lifecycle. An element can be released and still carry a
    // tbr on one unresolved value.


    part enumStatusOpen : EnumRendering {
        @MemoIdentity { :>> providedId = "ENUM-STATUS-001"; }
        attribute :>> enumValue = "StatusKind::open";
        attribute :>> label = "Open";
        attribute :>> shortLabel = "Open";
        attribute :>> enumColor = "#6B7280";
    }

    part enumStatusTbd : EnumRendering {
        @MemoIdentity { :>> providedId = "ENUM-STATUS-002"; }
        attribute :>> enumValue = "StatusKind::tbd";
        attribute :>> label = "To Be Determined";
        attribute :>> shortLabel = "TBD";
        attribute :>> enumColor = "#D97706";
    }

    part enumStatusTbr : EnumRendering {
        @MemoIdentity { :>> providedId = "ENUM-STATUS-003"; }
        attribute :>> enumValue = "StatusKind::tbr";
        attribute :>> label = "To Be Resolved";
        attribute :>> shortLabel = "TBR";
        attribute :>> enumColor = "#D97706";
    }

    part enumStatusTbc : EnumRendering {
        @MemoIdentity { :>> providedId = "ENUM-STATUS-004"; }
        attribute :>> enumValue = "StatusKind::tbc";
        attribute :>> label = "To Be Confirmed";
        attribute :>> shortLabel = "TBC";
        attribute :>> enumColor = "#D97706";
    }

    part enumStatusDone : EnumRendering {
        @MemoIdentity { :>> providedId = "ENUM-STATUS-005"; }
        attribute :>> enumValue = "StatusKind::done";
        attribute :>> label = "Done";
        attribute :>> shortLabel = "Done";
        attribute :>> enumColor = "#0F766E";
    }

    part enumStatusClosed : EnumRendering {
        @MemoIdentity { :>> providedId = "ENUM-STATUS-006"; }
        attribute :>> enumValue = "StatusKind::closed";
        attribute :>> label = "Closed";
        attribute :>> shortLabel = "Closed";
        attribute :>> enumColor = "#0F766E";
    }

    part enumElementProposed : EnumRendering {
        @MemoIdentity { :>> providedId = "ENUM-ELEM-001"; }
        attribute :>> enumValue = "ElementStatusKind::proposed";
        attribute :>> label = "Proposed";
        attribute :>> enumColor = "#6B7280";
    }

    part enumElementDraft : EnumRendering {
        @MemoIdentity { :>> providedId = "ENUM-ELEM-002"; }
        attribute :>> enumValue = "ElementStatusKind::draft";
        attribute :>> label = "Draft";
        attribute :>> enumColor = "#6B7280";
    }

    part enumElementInReview : EnumRendering {
        @MemoIdentity { :>> providedId = "ENUM-ELEM-003"; }
        attribute :>> enumValue = "ElementStatusKind::inReview";
        attribute :>> label = "In Review";
        attribute :>> enumColor = "#D97706";
    }

    part enumElementApproved : EnumRendering {
        @MemoIdentity { :>> providedId = "ENUM-ELEM-004"; }
        attribute :>> enumValue = "ElementStatusKind::approved";
        attribute :>> label = "Approved";
        attribute :>> enumColor = "#0F766E";
    }

    part enumElementReleased : EnumRendering {
        @MemoIdentity { :>> providedId = "ENUM-ELEM-005"; }
        attribute :>> enumValue = "ElementStatusKind::released";
        attribute :>> label = "Released";
        attribute :>> enumColor = "#0F766E";
    }

    part enumElementDeprecated : EnumRendering {
        @MemoIdentity { :>> providedId = "ENUM-ELEM-006"; }
        attribute :>> enumValue = "ElementStatusKind::deprecated";
        attribute :>> label = "Deprecated";
        attribute :>> enumColor = "#B45309";
    }

    part enumElementRetired : EnumRendering {
        @MemoIdentity { :>> providedId = "ENUM-ELEM-007"; }
        attribute :>> enumValue = "ElementStatusKind::retired";
        attribute :>> label = "Retired";
        attribute :>> enumColor = "#991B1B";
    }

    part enumCommentOpen : EnumRendering {
        @MemoIdentity { :>> providedId = "ENUM-CMT-001"; }
        attribute :>> enumValue = "CommentStatusKind::open";
        attribute :>> label = "Open";
        attribute :>> enumColor = "#2563EB";
    }

    part enumCommentAcknowledged : EnumRendering {
        @MemoIdentity { :>> providedId = "ENUM-CMT-002"; }
        attribute :>> enumValue = "CommentStatusKind::acknowledged";
        attribute :>> label = "Acknowledged";
        attribute :>> enumColor = "#2563EB";
    }

    part enumCommentAddressed : EnumRendering {
        @MemoIdentity { :>> providedId = "ENUM-CMT-003"; }
        attribute :>> enumValue = "CommentStatusKind::addressed";
        attribute :>> label = "Addressed";
        attribute :>> enumColor = "#0F766E";
    }

    part enumCommentResolved : EnumRendering {
        @MemoIdentity { :>> providedId = "ENUM-CMT-004"; }
        attribute :>> enumValue = "CommentStatusKind::resolved";
        attribute :>> label = "Resolved";
        attribute :>> enumColor = "#0F766E";
    }

    part enumCommentRejected : EnumRendering {
        @MemoIdentity { :>> providedId = "ENUM-CMT-005"; }
        attribute :>> enumValue = "CommentStatusKind::rejected";
        attribute :>> label = "Rejected";
        attribute :>> enumColor = "#991B1B";
    }

    // ── Kind colours: one hue per family, inherited by its kinds ─────────
    // Operational
    part kindOperationalParticipantRendering : KindRendering { :>> kindName = "OperationalParticipant"; :>> kindColor = "#0F766E"; }
    part kindOperationalEntityRendering : KindRendering { :>> kindName = "OperationalEntity"; :>> kindColor = "#0F766E"; }
    part kindOperationalCapabilityRendering : KindRendering { :>> kindName = "OperationalCapability"; :>> kindColor = "#0F766E"; }
    part kindMemoUseCaseRendering : KindRendering { :>> kindName = "MemoUseCase"; :>> kindColor = "#0F766E"; }
    part kindWorkflowRendering : KindRendering { :>> kindName = "Workflow"; :>> kindColor = "#0F766E"; }
    part kindScenarioStepRendering : KindRendering { :>> kindName = "ScenarioStep"; :>> kindColor = "#0F766E"; }
    part kindClinicalStepRendering : KindRendering { :>> kindName = "ClinicalStep"; :>> kindColor = "#0F766E"; }
    part kindOperativeActionRendering : KindRendering { :>> kindName = "OperativeAction"; :>> kindColor = "#0F766E"; }
    part kindScenarioRendering : KindRendering { :>> kindName = "Scenario"; :>> kindColor = "#0F766E"; }
    part kindClinicalScenarioRendering : KindRendering { :>> kindName = "ClinicalScenario"; :>> kindColor = "#0F766E"; }
    part kindOperativeScenarioRendering : KindRendering { :>> kindName = "OperativeScenario"; :>> kindColor = "#0F766E"; }
    part kindUseContextRendering : KindRendering { :>> kindName = "UseContext"; :>> kindColor = "#0F766E"; }
    part kindUseEnvironmentRendering : KindRendering { :>> kindName = "UseEnvironment"; :>> kindColor = "#0F766E"; }
    part kindMemoActorRendering : KindRendering { :>> kindName = "MemoActor"; :>> kindColor = "#0F766E"; }
    // Requirements
    part kindMemoRequirementElementRendering : KindRendering { :>> kindName = "MemoRequirementElement"; :>> kindColor = "#2563EB"; }
    part kindRequirementDriverRendering : KindRendering { :>> kindName = "RequirementDriver"; :>> kindColor = "#2563EB"; }
    part kindProductFeatureRendering : KindRendering { :>> kindName = "ProductFeature"; :>> kindColor = "#2563EB"; }
    part kindSystemConstantRendering : KindRendering { :>> kindName = "SystemConstant"; :>> kindColor = "#2563EB"; }
    part kindNotificationSpecRendering : KindRendering { :>> kindName = "NotificationSpec"; :>> kindColor = "#2563EB"; }
    // Functional
    part kindMemoFunctionRendering : KindRendering { :>> kindName = "MemoFunction"; :>> kindColor = "#EA580C"; }
    // A component function is a function one component owns: a darker shade of the functional colour, so a reader
    // tells it from a system function at a glance in every list and diagram.
    part kindComponentFunctionRendering : KindRendering { :>> kindName = "ComponentFunction"; :>> kindColor = "#9A3412"; }
    part kindFunctionalScenarioRendering : KindRendering { :>> kindName = "FunctionalScenario"; :>> kindColor = "#EA580C"; }
    part kindFunctionalStepRendering : KindRendering { :>> kindName = "FunctionalStep"; :>> kindColor = "#EA580C"; }
    part kindFunctionalFlowRendering : KindRendering { :>> kindName = "FunctionalFlow"; :>> kindColor = "#EA580C"; }
    part kindFunctionalExchangeRendering : KindRendering { :>> kindName = "FunctionalExchange"; :>> kindColor = "#EA580C"; }
    part kindStateMachineRendering : KindRendering { :>> kindName = "StateMachine"; :>> kindColor = "#EA580C"; }
    part kindModeConfigurationRendering : KindRendering { :>> kindName = "ModeConfiguration"; :>> kindColor = "#EA580C"; }
    // Logical
    part kindLogicalComponentRendering : KindRendering { :>> kindName = "LogicalComponent"; :>> kindColor = "#7C3AED"; }
    part kindIsolationBoundaryRendering : KindRendering { :>> kindName = "IsolationBoundary"; :>> kindColor = "#7C3AED"; }
    part kindFaultContainmentRegionRendering : KindRendering { :>> kindName = "FaultContainmentRegion"; :>> kindColor = "#7C3AED"; }
    part kindLogicalExchangeRendering : KindRendering { :>> kindName = "LogicalExchange"; :>> kindColor = "#7C3AED"; }
    // Interfaces
    part kindMemoInterfaceRendering : KindRendering { :>> kindName = "MemoInterface"; :>> kindColor = "#DB2777"; }
    part kindMemoPortRendering : KindRendering { :>> kindName = "MemoPort"; :>> kindColor = "#DB2777"; }
    part kindInterfaceElementRendering : KindRendering { :>> kindName = "InterfaceElement"; :>> kindColor = "#DB2777"; }
    part kindInterfaceItemRendering : KindRendering { :>> kindName = "InterfaceItem"; :>> kindColor = "#DB2777"; }
    part kindLogicalExchangeItemRendering : KindRendering { :>> kindName = "LogicalExchangeItem"; :>> kindColor = "#DB2777"; }
    part kindDataItemRendering : KindRendering { :>> kindName = "DataItem"; :>> kindColor = "#DB2777"; }
    // Software
    part kindSoftwareElementRendering : KindRendering { :>> kindName = "SoftwareElement"; :>> kindColor = "#D97706"; }
    part kindSoftwareProcessRendering : KindRendering { :>> kindName = "SoftwareProcess"; :>> kindColor = "#D97706"; }
    part kindSoftwareThreadRendering : KindRendering { :>> kindName = "SoftwareThread"; :>> kindColor = "#D97706"; }
    part kindSoftwareSubprogramRendering : KindRendering { :>> kindName = "SoftwareSubprogram"; :>> kindColor = "#D97706"; }
    part kindFirmwareComponentRendering : KindRendering { :>> kindName = "FirmwareComponent"; :>> kindColor = "#D97706"; }
    part kindCloudServiceRendering : KindRendering { :>> kindName = "CloudService"; :>> kindColor = "#D97706"; }
    part kindCloudDataStoreRendering : KindRendering { :>> kindName = "CloudDataStore"; :>> kindColor = "#D97706"; }
    part kindAlgorithmRendering : KindRendering { :>> kindName = "Algorithm"; :>> kindColor = "#D97706"; }
    part kindDataModelRendering : KindRendering { :>> kindName = "DataModel"; :>> kindColor = "#D97706"; }
    part kindConfigurationArtifactRendering : KindRendering { :>> kindName = "ConfigurationArtifact"; :>> kindColor = "#D97706"; }
    part kindSBOMEntryRendering : KindRendering { :>> kindName = "SBOMEntry"; :>> kindColor = "#D97706"; }
    part kindSoftwareBillOfMaterialsRendering : KindRendering { :>> kindName = "SoftwareBillOfMaterials"; :>> kindColor = "#D97706"; }
    // Hardware
    part kindPhysicalElementRendering : KindRendering { :>> kindName = "PhysicalElement"; :>> kindColor = "#475569"; }
    part kindNetworkInterfaceRendering : KindRendering { :>> kindName = "NetworkInterface"; :>> kindColor = "#475569"; }
    part kindPhysicalFlowRendering : KindRendering { :>> kindName = "PhysicalFlow"; :>> kindColor = "#475569"; }
    // User interface
    part kindUserInterfaceRendering : KindRendering { :>> kindName = "UserInterface"; :>> kindColor = "#0284C7"; }
    part kindUIStateRendering : KindRendering { :>> kindName = "UIState"; :>> kindColor = "#0284C7"; }
    part kindUIEventRendering : KindRendering { :>> kindName = "UIEvent"; :>> kindColor = "#0284C7"; }
    part kindInteractionFlowRendering : KindRendering { :>> kindName = "InteractionFlow"; :>> kindColor = "#0284C7"; }
    // Logical layering
    part kindLayerRendering : KindRendering { :>> kindName = "Layer"; :>> kindColor = "#2563EB"; }
    // Deployment
    part kindSoftwareDeploymentUnitRendering : KindRendering { :>> kindName = "SoftwareDeploymentUnit"; :>> kindColor = "#4338CA"; }
    part kindContainerImageRendering : KindRendering { :>> kindName = "ContainerImage"; :>> kindColor = "#4338CA"; }
    part kindRuntimeEnvironmentRendering : KindRendering { :>> kindName = "RuntimeEnvironment"; :>> kindColor = "#4338CA"; }
    part kindOperatingSystemRendering : KindRendering { :>> kindName = "OperatingSystem"; :>> kindColor = "#0F766E"; }
    part kindOperatingSystemKernelRendering : KindRendering { :>> kindName = "OperatingSystemKernel"; :>> kindColor = "#0F766E"; }
    part kindRTOSPartitionRendering : KindRendering { :>> kindName = "RTOSPartition"; :>> kindColor = "#4338CA"; }
    part kindHypervisorRendering : KindRendering { :>> kindName = "Hypervisor"; :>> kindColor = "#4338CA"; }
    part kindContainerRuntimeRendering : KindRendering { :>> kindName = "ContainerRuntime"; :>> kindColor = "#1D4ED8"; }
    part kindContainerRendering : KindRendering { :>> kindName = "Container"; :>> kindColor = "#1D4ED8"; }
    part kindFlowSpecificationRendering : KindRendering { :>> kindName = "FlowSpecification"; :>> kindColor = "#4338CA"; }
    part kindEndToEndFlowRendering : KindRendering { :>> kindName = "EndToEndFlow"; :>> kindColor = "#4338CA"; }
    // Risk
    part kindRiskItemRendering : KindRendering { :>> kindName = "RiskItem"; :>> kindColor = "#DC2626"; }
    part kindReasonablyForeseeableMisuseRendering : KindRendering { :>> kindName = "ReasonablyForeseeableMisuse"; :>> kindColor = "#DC2626"; }
    part kindSafetyRelatedCharacteristicRendering : KindRendering { :>> kindName = "SafetyRelatedCharacteristic"; :>> kindColor = "#DC2626"; }
    part kindFaultTreeNodeRendering : KindRendering { :>> kindName = "FaultTreeNode"; :>> kindColor = "#DC2626"; }
    part kindHAZOPNodeRendering : KindRendering { :>> kindName = "HAZOPNode"; :>> kindColor = "#DC2626"; }
    part kindRiskMatrixRendering : KindRendering { :>> kindName = "RiskMatrix"; :>> kindColor = "#DC2626"; }
    part kindOverallResidualRiskEvaluationRendering : KindRendering { :>> kindName = "OverallResidualRiskEvaluation"; :>> kindColor = "#DC2626"; }
    part kindDetectionMethodRendering : KindRendering { :>> kindName = "DetectionMethod"; :>> kindColor = "#DC2626"; }
    part kindBenefitRendering : KindRendering { :>> kindName = "Benefit"; :>> kindColor = "#DC2626"; }
    // Cybersecurity
    part kindCybersecurityAssetRendering : KindRendering { :>> kindName = "CybersecurityAsset"; :>> kindColor = "#1F2937"; }
    part kindAttackSurfaceRendering : KindRendering { :>> kindName = "AttackSurface"; :>> kindColor = "#1F2937"; }
    part kindAttackTechniqueRendering : KindRendering { :>> kindName = "AttackTechnique"; :>> kindColor = "#1F2937"; }
    part kindCyberRiskAssessmentRendering : KindRendering { :>> kindName = "CyberRiskAssessment"; :>> kindColor = "#1F2937"; }
    part kindCybersecurityAssumptionRendering : KindRendering { :>> kindName = "CybersecurityAssumption"; :>> kindColor = "#1F2937"; }
    part kindSecurityPropertyRendering : KindRendering { :>> kindName = "SecurityProperty"; :>> kindColor = "#1F2937"; }
    part kindThreatActorRendering : KindRendering { :>> kindName = "ThreatActor"; :>> kindColor = "#1F2937"; }
    part kindVulnerabilityRendering : KindRendering { :>> kindName = "Vulnerability"; :>> kindColor = "#1F2937"; }
    // Human factors
    part kindUseErrorRendering : KindRendering { :>> kindName = "UseError"; :>> kindColor = "#C026D3"; }
    part kindTaskDifficultyAssessmentRendering : KindRendering { :>> kindName = "TaskDifficultyAssessment"; :>> kindColor = "#C026D3"; }
    // Verification
    part kindMemoVerificationCaseRendering : KindRendering { :>> kindName = "MemoVerificationCase"; :>> kindColor = "#16A34A"; }
    part kindMemoEvidenceRendering : KindRendering { :>> kindName = "MemoEvidence"; :>> kindColor = "#16A34A"; }
    part kindTestStepRendering : KindRendering { :>> kindName = "TestStep"; :>> kindColor = "#16A34A"; }
    part kindClinicalEvaluationRendering : KindRendering { :>> kindName = "ClinicalEvaluation"; :>> kindColor = "#16A34A"; }
}
