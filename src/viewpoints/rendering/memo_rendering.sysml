// Architecture-layer rendering and Model Explorer taxonomy.
//
// How MEMO's own kinds are grouped and presented is ontology metadata, not an
// application setting, so it is SysML here and the ontology carries its own
// taxonomy wherever it is resolved.
//
// A layer has one hue. Architecture is on the cool side of the colour wheel:
// operational and functional blue, logical deeper blue, software violet, hardware
// purple. Assurance runs from red to orange, and documents are yellow-green. The kinds of a layer take slight variations
// of its hue. The colours are the ontology's authored default; an application may
// theme over them, and need not supply them for the model to be complete.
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

    // What another format calls one kind of element, so an export reads its
    // vocabulary here and holds no list of its own.
    //
    // A term for `kindName` also covers the kinds that specialize it, until one
    // has a term of its own in the same column. With `attributeValue`, the term
    // applies only to an element that states that value.
    part def ExchangeTerm :> MemoPart {
        @MemoIdentity { :>> label = "Exchange term"; }
        attribute exchangeFormat : String;
        attribute exchangeColumn : String;
        attribute kindName : String;
        attribute attributeValue : String[0..1];
        attribute exchangeValue : String;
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
        attribute :>> layerColor = "#0D54A8";
    }

    part layerBehavioralRendering : LayerRendering {
        @MemoIdentity { :>> providedId = "LAYER-BEHAVIORAL"; :>> label = "BehavioralLayerRendering"; }
        attribute :>> layerId = "behavioral";
        attribute :>> layerLabel = "Behavioral";
        attribute :>> layerColor = "#1565C0";
    }

    part layerFunctionalRendering : LayerRendering {
        @MemoIdentity { :>> providedId = "LAYER-FUNCTIONAL"; :>> label = "FunctionalLayerRendering"; }
        attribute :>> layerId = "functional";
        attribute :>> layerLabel = "Functional";
        attribute :>> layerColor = "#1E72CE";
    }

    part layerLogicalRendering : LayerRendering {
        @MemoIdentity { :>> providedId = "LAYER-LOGICAL"; :>> label = "LogicalLayerRendering"; }
        attribute :>> layerId = "logical";
        attribute :>> layerLabel = "Logical";
        attribute :>> layerColor = "#00897B";
    }

    part layerSoftwareRendering : LayerRendering {
        @MemoIdentity { :>> providedId = "LAYER-SOFTWARE"; :>> label = "SoftwareLayerRendering"; }
        attribute :>> layerId = "software";
        attribute :>> layerLabel = "Software";
        attribute :>> layerColor = "#5E35B1";
    }

    part layerSoftwareExtensionRendering : LayerRendering {
        @MemoIdentity { :>> providedId = "LAYER-SOFTWARE-EXTENSION"; :>> label = "Software Extension (ROS)LayerRendering"; }
        attribute :>> layerId = "software-extension";
        attribute :>> layerLabel = "Software Extension (ROS)";
        attribute :>> layerColor = "#5E35B1";
    }

    part layerHardwareRendering : LayerRendering {
        @MemoIdentity { :>> providedId = "LAYER-HARDWARE"; :>> label = "HardwareLayerRendering"; }
        attribute :>> layerId = "hardware";
        attribute :>> layerLabel = "Hardware";
        attribute :>> layerColor = "#1E4068";
    }

    part layerSafetyRendering : LayerRendering {
        @MemoIdentity { :>> providedId = "LAYER-SAFETY"; :>> label = "SafetyLayerRendering"; }
        attribute :>> layerId = "safety";
        attribute :>> layerLabel = "Safety";
        attribute :>> layerColor = "#DC3335";
    }

    part layerSecurityRendering : LayerRendering {
        @MemoIdentity { :>> providedId = "LAYER-SECURITY"; :>> label = "SecurityLayerRendering"; }
        attribute :>> layerId = "security";
        attribute :>> layerLabel = "Security";
        attribute :>> layerColor = "#7047C4";
    }

    part layerPrivacyRendering : LayerRendering {
        @MemoIdentity { :>> providedId = "LAYER-PRIVACY"; :>> label = "PrivacyLayerRendering"; }
        attribute :>> layerId = "privacy";
        attribute :>> layerLabel = "Privacy";
        attribute :>> layerColor = "#7047C4";
    }

    part layerVerificationRendering : LayerRendering {
        @MemoIdentity { :>> providedId = "LAYER-VERIFICATION"; :>> label = "VerificationLayerRendering"; }
        attribute :>> layerId = "verification";
        attribute :>> layerLabel = "Verification";
        attribute :>> layerColor = "#D47B0C";
    }

    part layerImplementationRendering : LayerRendering {
        @MemoIdentity { :>> providedId = "LAYER-IMPLEMENTATION"; :>> label = "ImplementationLayerRendering"; }
        attribute :>> layerId = "implementation";
        attribute :>> layerLabel = "Implementation";
        attribute :>> layerColor = "#5E35B1";
    }

    part layerRealizationRendering : LayerRendering {
        @MemoIdentity { :>> providedId = "LAYER-REALIZATION"; :>> label = "RealizationLayerRendering"; }
        attribute :>> layerId = "realization";
        attribute :>> layerLabel = "Realization";
        attribute :>> layerColor = "#1E4068";
    }

    part layerRequirementsRendering : LayerRendering {
        @MemoIdentity { :>> providedId = "LAYER-REQUIREMENTS"; :>> label = "RequirementsLayerRendering"; }
        attribute :>> layerId = "requirements";
        attribute :>> layerLabel = "Requirements";
        attribute :>> layerColor = "#E54D1F";
    }

    part layerSafetyRiskRendering : LayerRendering {
        @MemoIdentity { :>> providedId = "LAYER-SAFETY-RISK"; :>> label = "SafetyRiskLayerRendering"; }
        attribute :>> layerId = "safety-risk";
        attribute :>> layerLabel = "Safety Risk";
        attribute :>> layerColor = "#DC3335";
    }

    part layerCybersecurityRendering : LayerRendering {
        @MemoIdentity { :>> providedId = "LAYER-CYBERSECURITY"; :>> label = "CybersecurityLayerRendering"; }
        attribute :>> layerId = "cybersecurity";
        attribute :>> layerLabel = "Cybersecurity";
        attribute :>> layerColor = "#7047C4";
    }

    part layerHumanFactorsRendering : LayerRendering {
        @MemoIdentity { :>> providedId = "LAYER-HUMAN-FACTORS"; :>> label = "HumanFactorsLayerRendering"; }
        attribute :>> layerId = "human-factors";
        attribute :>> layerLabel = "Human Factors";
        attribute :>> layerColor = "#DF6712";
    }

    part layerVerificationValidationRendering : LayerRendering {
        @MemoIdentity { :>> providedId = "LAYER-VERIFICATION-VALIDATION"; :>> label = "VerificationValidationLayerRendering"; }
        attribute :>> layerId = "verification-validation";
        attribute :>> layerLabel = "Verification Validation";
        attribute :>> layerColor = "#D47B0C";
    }

    part layerArtifactsRendering : LayerRendering {
        @MemoIdentity { :>> providedId = "LAYER-ARTIFACTS"; :>> label = "ArtifactsLayerRendering"; }
        attribute :>> layerId = "artifacts";
        attribute :>> layerLabel = "Artifacts";
        attribute :>> layerColor = "#559E22";
    }

    part layerCoreRendering : LayerRendering {
        @MemoIdentity { :>> providedId = "LAYER-CORE"; :>> label = "CoreLayerRendering"; }
        attribute :>> layerId = "core";
        attribute :>> layerLabel = "Core";
        attribute :>> layerColor = "#6B7888";
    }

    part layerMethodologyRendering : LayerRendering {
        @MemoIdentity { :>> providedId = "LAYER-METHODOLOGY"; :>> label = "MethodologyLayerRendering"; }
        attribute :>> layerId = "methodology";
        attribute :>> layerLabel = "Methodology";
        attribute :>> layerColor = "#6B7888";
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

    // ── Kind colours: one hue per layer, with slight variations between its kinds ─────────
    // Operational: who and where, the clinical level and capabilities, then the operational level and features
    part kindOperationalParticipantRendering : KindRendering { :>> kindName = "OperationalParticipant"; :>> kindColor = "#1565C0"; }
    part kindOperationalEntityRendering : KindRendering { :>> kindName = "OperationalEntity"; :>> kindColor = "#1565C0"; }
    part kindUseContextRendering : KindRendering { :>> kindName = "UseContext"; :>> kindColor = "#1565C0"; }
    part kindUseEnvironmentRendering : KindRendering { :>> kindName = "UseEnvironment"; :>> kindColor = "#1565C0"; }
    part kindMemoActorRendering : KindRendering { :>> kindName = "MemoActor"; :>> kindColor = "#1565C0"; }
    part kindOperationalCapabilityRendering : KindRendering { :>> kindName = "OperationalCapability"; :>> kindColor = "#1976D2"; }
    part kindClinicalUseCaseRendering : KindRendering { :>> kindName = "ClinicalUseCase"; :>> kindColor = "#1976D2"; }
    part kindClinicalWorkflowRendering : KindRendering { :>> kindName = "ClinicalWorkflow"; :>> kindColor = "#1976D2"; }
    part kindClinicalScenarioRendering : KindRendering { :>> kindName = "ClinicalScenario"; :>> kindColor = "#1976D2"; }
    part kindClinicalStepRendering : KindRendering { :>> kindName = "ClinicalStep"; :>> kindColor = "#1976D2"; }
    part kindProductFeatureRendering : KindRendering { :>> kindName = "ProductFeature"; :>> kindColor = "#0D54A8"; }
    part kindMemoUseCaseRendering : KindRendering { :>> kindName = "MemoUseCase"; :>> kindColor = "#0D54A8"; }
    part kindWorkflowRendering : KindRendering { :>> kindName = "Workflow"; :>> kindColor = "#0D54A8"; }
    part kindScenarioRendering : KindRendering { :>> kindName = "Scenario"; :>> kindColor = "#0D54A8"; }
    part kindOperativeScenarioRendering : KindRendering { :>> kindName = "OperativeScenario"; :>> kindColor = "#0D54A8"; }
    part kindScenarioStepRendering : KindRendering { :>> kindName = "ScenarioStep"; :>> kindColor = "#0D54A8"; }
    part kindOperativeActionRendering : KindRendering { :>> kindName = "OperativeAction"; :>> kindColor = "#0D54A8"; }
    // Requirements
    part kindMemoRequirementElementRendering : KindRendering { :>> kindName = "MemoRequirementElement"; :>> kindColor = "#E54D1F"; }
    part kindRequirementDriverRendering : KindRendering { :>> kindName = "RequirementDriver"; :>> kindColor = "#E54D1F"; }
    part kindSystemConstantRendering : KindRendering { :>> kindName = "SystemConstant"; :>> kindColor = "#DA420F"; }
    part kindNotificationSpecRendering : KindRendering { :>> kindName = "NotificationSpec"; :>> kindColor = "#DA420F"; }
    // Functional
    part kindMemoFunctionRendering : KindRendering { :>> kindName = "MemoFunction"; :>> kindColor = "#1E72CE"; }
    part kindFunctionalScenarioRendering : KindRendering { :>> kindName = "FunctionalScenario"; :>> kindColor = "#1E72CE"; }
    part kindFunctionalStepRendering : KindRendering { :>> kindName = "FunctionalStep"; :>> kindColor = "#1E72CE"; }
    part kindFunctionalFlowRendering : KindRendering { :>> kindName = "FunctionalFlow"; :>> kindColor = "#1E72CE"; }
    part kindFunctionalExchangeRendering : KindRendering { :>> kindName = "FunctionalExchange"; :>> kindColor = "#1E72CE"; }
    part kindStateMachineRendering : KindRendering { :>> kindName = "StateMachine"; :>> kindColor = "#1565C0"; }
    part kindModeConfigurationRendering : KindRendering { :>> kindName = "ModeConfiguration"; :>> kindColor = "#1565C0"; }
    part kindBehaviorTreeRendering : KindRendering { :>> kindName = "BehaviorTree"; :>> kindColor = "#1565C0"; }
    part kindBehaviorTreeNodeRendering : KindRendering { :>> kindName = "BehaviorTreeNode"; :>> kindColor = "#1565C0"; }
    part kindBehaviorTreeControlNodeRendering : KindRendering { :>> kindName = "BehaviorTreeControlNode"; :>> kindColor = "#1565C0"; }
    part kindBehaviorTreeDecoratorNodeRendering : KindRendering { :>> kindName = "BehaviorTreeDecoratorNode"; :>> kindColor = "#1565C0"; }
    part kindBehaviorTreeActionNodeRendering : KindRendering { :>> kindName = "BehaviorTreeActionNode"; :>> kindColor = "#1565C0"; }
    part kindBehaviorTreeConditionNodeRendering : KindRendering { :>> kindName = "BehaviorTreeConditionNode"; :>> kindColor = "#1565C0"; }
    part kindBehaviorTreeSubTreeRendering : KindRendering { :>> kindName = "BehaviorTreeSubTree"; :>> kindColor = "#1565C0"; }
    // A component function is a function one component owns: a deeper shade of the functional colour, so a reader
    // tells it from a system function at a glance in every list and diagram.
    part kindComponentFunctionRendering : KindRendering { :>> kindName = "ComponentFunction"; :>> kindColor = "#0D54A8"; }
    // Logical: systems, then the components they are made of
    part kindSystemRendering : KindRendering { :>> kindName = "System"; :>> kindColor = "#00796B"; }
    part kindSystemOfSystemsRendering : KindRendering { :>> kindName = "SystemOfSystems"; :>> kindColor = "#00796B"; }
    part kindVirtualSystemRendering : KindRendering { :>> kindName = "VirtualSystem"; :>> kindColor = "#00796B"; }
    part kindLogicalComponentRendering : KindRendering { :>> kindName = "LogicalComponent"; :>> kindColor = "#00897B"; }
    part kindComponentContainerRendering : KindRendering { :>> kindName = "ComponentContainer"; :>> kindColor = "#048578"; }
    part kindIsolationBoundaryRendering : KindRendering { :>> kindName = "IsolationBoundary"; :>> kindColor = "#048578"; }
    part kindFaultContainmentRegionRendering : KindRendering { :>> kindName = "FaultContainmentRegion"; :>> kindColor = "#048578"; }
    part kindLayerRendering : KindRendering { :>> kindName = "Layer"; :>> kindColor = "#048578"; }
    // Interfaces
    part kindMemoInterfaceRendering : KindRendering { :>> kindName = "MemoInterface"; :>> kindColor = "#00695C"; }
    part kindMemoPortRendering : KindRendering { :>> kindName = "MemoPort"; :>> kindColor = "#00695C"; }
    part kindInterfaceElementRendering : KindRendering { :>> kindName = "InterfaceElement"; :>> kindColor = "#00695C"; }
    part kindLogicalExchangeRendering : KindRendering { :>> kindName = "LogicalExchange"; :>> kindColor = "#00695C"; }
    part kindInterfaceItemRendering : KindRendering { :>> kindName = "InterfaceItem"; :>> kindColor = "#048578"; }
    part kindLogicalExchangeItemRendering : KindRendering { :>> kindName = "LogicalExchangeItem"; :>> kindColor = "#048578"; }
    part kindDataItemRendering : KindRendering { :>> kindName = "DataItem"; :>> kindColor = "#048578"; }
    // Software
    part kindSoftwareElementRendering : KindRendering { :>> kindName = "SoftwareElement"; :>> kindColor = "#5E35B1"; }
    part kindSoftwareProcessRendering : KindRendering { :>> kindName = "SoftwareProcess"; :>> kindColor = "#5E35B1"; }
    part kindSoftwareThreadRendering : KindRendering { :>> kindName = "SoftwareThread"; :>> kindColor = "#5E35B1"; }
    part kindSoftwareSubprogramRendering : KindRendering { :>> kindName = "SoftwareSubprogram"; :>> kindColor = "#5E35B1"; }
    part kindFirmwareComponentRendering : KindRendering { :>> kindName = "FirmwareComponent"; :>> kindColor = "#5E35B1"; }
    part kindAlgorithmRendering : KindRendering { :>> kindName = "Algorithm"; :>> kindColor = "#5E35B1"; }
    part kindDataModelRendering : KindRendering { :>> kindName = "DataModel"; :>> kindColor = "#5E35B1"; }
    part kindConfigurationArtifactRendering : KindRendering { :>> kindName = "ConfigurationArtifact"; :>> kindColor = "#5E35B1"; }
    part kindSBOMEntryRendering : KindRendering { :>> kindName = "SBOMEntry"; :>> kindColor = "#5E35B1"; }
    part kindSoftwareBillOfMaterialsRendering : KindRendering { :>> kindName = "SoftwareBillOfMaterials"; :>> kindColor = "#5E35B1"; }
    part kindCloudServiceRendering : KindRendering { :>> kindName = "CloudService"; :>> kindColor = "#7047C4"; }
    part kindCloudDataStoreRendering : KindRendering { :>> kindName = "CloudDataStore"; :>> kindColor = "#7047C4"; }
    part kindSOUPSoftwareModuleRendering : KindRendering { :>> kindName = "SOUPSoftwareModule"; :>> kindColor = "#512DA8"; }
    part kindAPICallRendering : KindRendering { :>> kindName = "APICall"; :>> kindColor = "#512DA8"; }
    part kindOTSSoftwareComponentRendering : KindRendering { :>> kindName = "OTSSoftwareComponent"; :>> kindColor = "#512DA8"; }
    // Hardware: assemblies, components, and what connects them
    part kindPhysicalElementRendering : KindRendering { :>> kindName = "PhysicalElement"; :>> kindColor = "#1E4068"; }
    part kindPhysicalComponentRendering : KindRendering { :>> kindName = "PhysicalComponent"; :>> kindColor = "#264F7D"; }
    part kindProcessingNodeRendering : KindRendering { :>> kindName = "ProcessingNode"; :>> kindColor = "#173457"; }
    part kindMemoryDeviceRendering : KindRendering { :>> kindName = "MemoryDevice"; :>> kindColor = "#173457"; }
    part kindNetworkInterfaceRendering : KindRendering { :>> kindName = "NetworkInterface"; :>> kindColor = "#234A75"; }
    part kindPhysicalFlowRendering : KindRendering { :>> kindName = "PhysicalFlow"; :>> kindColor = "#234A75"; }
    // User interface
    part kindUserInterfaceRendering : KindRendering { :>> kindName = "UserInterface"; :>> kindColor = "#6A42C2"; }
    part kindUIElementRendering : KindRendering { :>> kindName = "UIElement"; :>> kindColor = "#6A42C2"; }
    part kindUIStateRendering : KindRendering { :>> kindName = "UIState"; :>> kindColor = "#6A42C2"; }
    part kindUIEventRendering : KindRendering { :>> kindName = "UIEvent"; :>> kindColor = "#6A42C2"; }
    part kindUIActionRendering : KindRendering { :>> kindName = "UIAction"; :>> kindColor = "#6A42C2"; }
    part kindInteractionFlowRendering : KindRendering { :>> kindName = "InteractionFlow"; :>> kindColor = "#6A42C2"; }
    // Deployment: software as it is put into service
    part kindSoftwareDeploymentUnitRendering : KindRendering { :>> kindName = "SoftwareDeploymentUnit"; :>> kindColor = "#512DA8"; }
    part kindContainerImageRendering : KindRendering { :>> kindName = "ContainerImage"; :>> kindColor = "#512DA8"; }
    part kindContainerRendering : KindRendering { :>> kindName = "Container"; :>> kindColor = "#512DA8"; }
    part kindContainerRuntimeRendering : KindRendering { :>> kindName = "ContainerRuntime"; :>> kindColor = "#512DA8"; }
    part kindRuntimeEnvironmentRendering : KindRendering { :>> kindName = "RuntimeEnvironment"; :>> kindColor = "#7047C4"; }
    part kindOperatingSystemRendering : KindRendering { :>> kindName = "OperatingSystem"; :>> kindColor = "#7047C4"; }
    part kindOperatingSystemKernelRendering : KindRendering { :>> kindName = "OperatingSystemKernel"; :>> kindColor = "#7047C4"; }
    part kindRTOSPartitionRendering : KindRendering { :>> kindName = "RTOSPartition"; :>> kindColor = "#7047C4"; }
    part kindHypervisorRendering : KindRendering { :>> kindName = "Hypervisor"; :>> kindColor = "#7047C4"; }
    part kindFlowSpecificationRendering : KindRendering { :>> kindName = "FlowSpecification"; :>> kindColor = "#5E35B1"; }
    part kindEndToEndFlowRendering : KindRendering { :>> kindName = "EndToEndFlow"; :>> kindColor = "#5E35B1"; }
    // Risk: hazards and risks in the layer's own red, analyses lighter, controls deeper
    part kindRiskItemRendering : KindRendering { :>> kindName = "RiskItem"; :>> kindColor = "#DC3335"; }
    part kindRiskRendering : KindRendering { :>> kindName = "Risk"; :>> kindColor = "#DC3335"; }
    part kindReasonablyForeseeableMisuseRendering : KindRendering { :>> kindName = "ReasonablyForeseeableMisuse"; :>> kindColor = "#DC3335"; }
    part kindSafetyRelatedCharacteristicRendering : KindRendering { :>> kindName = "SafetyRelatedCharacteristic"; :>> kindColor = "#DC3335"; }
    part kindRiskMatrixRendering : KindRendering { :>> kindName = "RiskMatrix"; :>> kindColor = "#DC3335"; }
    part kindOverallResidualRiskEvaluationRendering : KindRendering { :>> kindName = "OverallResidualRiskEvaluation"; :>> kindColor = "#DC3335"; }
    part kindBenefitRendering : KindRendering { :>> kindName = "Benefit"; :>> kindColor = "#DC3335"; }
    part kindFailureModeRendering : KindRendering { :>> kindName = "FailureMode"; :>> kindColor = "#E73F3E"; }
    part kindFailureEffectRendering : KindRendering { :>> kindName = "FailureEffect"; :>> kindColor = "#E73F3E"; }
    part kindFailureCauseRendering : KindRendering { :>> kindName = "FailureCause"; :>> kindColor = "#E73F3E"; }
    part kindFMEAWorksheetRendering : KindRendering { :>> kindName = "FMEAWorksheet"; :>> kindColor = "#E73F3E"; }
    part kindFMEAActionRendering : KindRendering { :>> kindName = "FMEAAction"; :>> kindColor = "#E73F3E"; }
    part kindFaultTreeRendering : KindRendering { :>> kindName = "FaultTree"; :>> kindColor = "#E73F3E"; }
    part kindFaultTreeNodeRendering : KindRendering { :>> kindName = "FaultTreeNode"; :>> kindColor = "#E73F3E"; }
    part kindHAZOPStudyRendering : KindRendering { :>> kindName = "HAZOPStudy"; :>> kindColor = "#E73F3E"; }
    part kindHAZOPNodeRendering : KindRendering { :>> kindName = "HAZOPNode"; :>> kindColor = "#E73F3E"; }
    part kindDetectionMethodRendering : KindRendering { :>> kindName = "DetectionMethod"; :>> kindColor = "#E73F3E"; }
    part kindRiskControlMeasureRendering : KindRendering { :>> kindName = "RiskControlMeasure"; :>> kindColor = "#D1262C"; }
    // Cybersecurity
    part kindSecurityAssessmentScopeRendering : KindRendering { :>> kindName = "SecurityAssessmentScope"; :>> kindColor = "#7047C4"; }
    part kindCybersecurityAssetRendering : KindRendering { :>> kindName = "CybersecurityAsset"; :>> kindColor = "#7047C4"; }
    part kindStoredInformationRendering : KindRendering { :>> kindName = "StoredInformation"; :>> kindColor = "#7047C4"; }
    part kindAttackSurfaceRendering : KindRendering { :>> kindName = "AttackSurface"; :>> kindColor = "#7047C4"; }
    part kindAttackSurfaceExclusionRendering : KindRendering { :>> kindName = "AttackSurfaceExclusion"; :>> kindColor = "#7047C4"; }
    part kindAttackTechniqueRendering : KindRendering { :>> kindName = "AttackTechnique"; :>> kindColor = "#7047C4"; }
    part kindAttackPathRendering : KindRendering { :>> kindName = "AttackPath"; :>> kindColor = "#7047C4"; }
    part kindCyberRiskAssessmentRendering : KindRendering { :>> kindName = "CyberRiskAssessment"; :>> kindColor = "#7047C4"; }
    part kindVulnerabilityAssessmentRendering : KindRendering { :>> kindName = "VulnerabilityAssessment"; :>> kindColor = "#7047C4"; }
    part kindCybersecurityAssumptionRendering : KindRendering { :>> kindName = "CybersecurityAssumption"; :>> kindColor = "#7047C4"; }
    part kindSecurityPropertyRendering : KindRendering { :>> kindName = "SecurityProperty"; :>> kindColor = "#7047C4"; }
    part kindThreatActorRendering : KindRendering { :>> kindName = "ThreatActor"; :>> kindColor = "#7047C4"; }
    part kindVulnerabilityRendering : KindRendering { :>> kindName = "Vulnerability"; :>> kindColor = "#7047C4"; }
    part kindThreatRendering : KindRendering { :>> kindName = "Threat"; :>> kindColor = "#7047C4"; }
    part kindCyberRiskRendering : KindRendering { :>> kindName = "CyberRisk"; :>> kindColor = "#7047C4"; }
    part kindCyberMitigationRendering : KindRendering { :>> kindName = "CyberMitigation"; :>> kindColor = "#7047C4"; }
    // Human factors
    part kindUseErrorRendering : KindRendering { :>> kindName = "UseError"; :>> kindColor = "#DF6712"; }
    part kindTaskDifficultyAssessmentRendering : KindRendering { :>> kindName = "TaskDifficultyAssessment"; :>> kindColor = "#D35F05"; }
    // Verification
    part kindMemoVerificationCaseRendering : KindRendering { :>> kindName = "MemoVerificationCase"; :>> kindColor = "#D47B0C"; }
    part kindClinicalEvaluationRendering : KindRendering { :>> kindName = "ClinicalEvaluation"; :>> kindColor = "#D47B0C"; }
    part kindMemoEvidenceRendering : KindRendering { :>> kindName = "MemoEvidence"; :>> kindColor = "#C87307"; }
    part kindTestStepRendering : KindRendering { :>> kindName = "TestStep"; :>> kindColor = "#C87307"; }
    // Documents and records
    part kindMemoArtifactRendering : KindRendering { :>> kindName = "MemoArtifact"; :>> kindColor = "#559E22"; }

    // ── SPECTRA CSV 1.0 beta 1 (OMG ptc/25-07-01) ───────────────────────
    // The literals its columns accept, for the MEMO kinds that say the same. A
    // kind that only comes close has no term: the export then leaves the value out.
    part spectraArtifactsCategoryHardwareComponent : ExchangeTerm { :>> exchangeFormat = "SPECTRA CSV 1.0 beta 1"; :>> exchangeColumn = "Artifacts.Category"; :>> kindName = "HardwareComponent"; :>> exchangeValue = "Hardware"; }
    part spectraArtifactsCategoryHardwareAssembly : ExchangeTerm { :>> exchangeFormat = "SPECTRA CSV 1.0 beta 1"; :>> exchangeColumn = "Artifacts.Category"; :>> kindName = "HardwareAssembly"; :>> exchangeValue = "Hardware"; }
    part spectraArtifactsCategoryFirmwareComponent : ExchangeTerm { :>> exchangeFormat = "SPECTRA CSV 1.0 beta 1"; :>> exchangeColumn = "Artifacts.Category"; :>> kindName = "FirmwareComponent"; :>> exchangeValue = "Firmware"; }
    part spectraArtifactsCategoryProcessingNode : ExchangeTerm { :>> exchangeFormat = "SPECTRA CSV 1.0 beta 1"; :>> exchangeColumn = "Artifacts.Category"; :>> kindName = "ProcessingNode"; :>> exchangeValue = "Hardware"; }
    part spectraArtifactsCategoryMemoryDevice : ExchangeTerm { :>> exchangeFormat = "SPECTRA CSV 1.0 beta 1"; :>> exchangeColumn = "Artifacts.Category"; :>> kindName = "MemoryDevice"; :>> exchangeValue = "StorageMedia"; }
    part spectraArtifactsCategoryNetworkInterface : ExchangeTerm { :>> exchangeFormat = "SPECTRA CSV 1.0 beta 1"; :>> exchangeColumn = "Artifacts.Category"; :>> kindName = "NetworkInterface"; :>> exchangeValue = "NetworkController"; }
    part spectraArtifactsCategoryOperatingSystem : ExchangeTerm { :>> exchangeFormat = "SPECTRA CSV 1.0 beta 1"; :>> exchangeColumn = "Artifacts.Category"; :>> kindName = "OperatingSystem"; :>> exchangeValue = "OperatingSystem"; }
    part spectraArtifactsCategoryHypervisor : ExchangeTerm { :>> exchangeFormat = "SPECTRA CSV 1.0 beta 1"; :>> exchangeColumn = "Artifacts.Category"; :>> kindName = "Hypervisor"; :>> exchangeValue = "Hypervisor"; }
    part spectraArtifactsCategorySoftwareComponent : ExchangeTerm { :>> exchangeFormat = "SPECTRA CSV 1.0 beta 1"; :>> exchangeColumn = "Artifacts.Category"; :>> kindName = "SoftwareComponent"; :>> exchangeValue = "Application"; }
    part spectraArtifactsCategorySoftwareModule : ExchangeTerm { :>> exchangeFormat = "SPECTRA CSV 1.0 beta 1"; :>> exchangeColumn = "Artifacts.Category"; :>> kindName = "SoftwareModule"; :>> exchangeValue = "Library"; }
    part spectraArtifactsCategoryRuntimeEnvironment : ExchangeTerm { :>> exchangeFormat = "SPECTRA CSV 1.0 beta 1"; :>> exchangeColumn = "Artifacts.Category"; :>> kindName = "RuntimeEnvironment"; :>> exchangeValue = "Platform"; }
    part spectraArtifactsCategoryContainerRuntime : ExchangeTerm { :>> exchangeFormat = "SPECTRA CSV 1.0 beta 1"; :>> exchangeColumn = "Artifacts.Category"; :>> kindName = "ContainerRuntime"; :>> exchangeValue = "ContainerManager"; }
    part spectraArtifactsCategoryCloudDataStore : ExchangeTerm { :>> exchangeFormat = "SPECTRA CSV 1.0 beta 1"; :>> exchangeColumn = "Artifacts.Category"; :>> kindName = "CloudDataStore"; :>> exchangeValue = "Database"; }
    part spectraArtifactsCategoryProcessingNodeDSP : ExchangeTerm { :>> exchangeFormat = "SPECTRA CSV 1.0 beta 1"; :>> exchangeColumn = "Artifacts.Category"; :>> kindName = "ProcessingNode"; :>> attributeValue = "ProcessingNodeKind::DSP"; :>> exchangeValue = "DSP"; }
    part spectraUnitsTraitsSensor : ExchangeTerm { :>> exchangeFormat = "SPECTRA CSV 1.0 beta 1"; :>> exchangeColumn = "Units.Traits"; :>> kindName = "Sensor"; :>> exchangeValue = "Sensor"; }
    part spectraUnitsTraitsActuator : ExchangeTerm { :>> exchangeFormat = "SPECTRA CSV 1.0 beta 1"; :>> exchangeColumn = "Units.Traits"; :>> kindName = "Actuator"; :>> exchangeValue = "Actuator"; }
    part spectraUnitsTraitsUserInterface : ExchangeTerm { :>> exchangeFormat = "SPECTRA CSV 1.0 beta 1"; :>> exchangeColumn = "Units.Traits"; :>> kindName = "UserInterface"; :>> exchangeValue = "UI"; }
    part spectraUnitsTraitsProcessingNode : ExchangeTerm { :>> exchangeFormat = "SPECTRA CSV 1.0 beta 1"; :>> exchangeColumn = "Units.Traits"; :>> kindName = "ProcessingNode"; :>> exchangeValue = "ProcessingElement"; }
    part spectraUnitsTraitsLogicalComponentUserInterface : ExchangeTerm { :>> exchangeFormat = "SPECTRA CSV 1.0 beta 1"; :>> exchangeColumn = "Units.Traits"; :>> kindName = "LogicalComponent"; :>> attributeValue = "ComponentRoleKind::userInterface"; :>> exchangeValue = "UI"; }
    part spectraUnitsTraitsLogicalComponentControlElement : ExchangeTerm { :>> exchangeFormat = "SPECTRA CSV 1.0 beta 1"; :>> exchangeColumn = "Units.Traits"; :>> kindName = "LogicalComponent"; :>> attributeValue = "ComponentRoleKind::controlElement"; :>> exchangeValue = "Controller"; }
    part spectraUnitsTraitsCyberMitigationAuthentication : ExchangeTerm { :>> exchangeFormat = "SPECTRA CSV 1.0 beta 1"; :>> exchangeColumn = "Units.Traits"; :>> kindName = "CyberMitigation"; :>> attributeValue = "CyberControlKind::authentication"; :>> exchangeValue = "IdentificationAuthentication"; }
    part spectraUnitsTraitsCyberMitigationAuthorization : ExchangeTerm { :>> exchangeFormat = "SPECTRA CSV 1.0 beta 1"; :>> exchangeColumn = "Units.Traits"; :>> kindName = "CyberMitigation"; :>> attributeValue = "CyberControlKind::authorization"; :>> exchangeValue = "AccessControl"; }
    part spectraUnitsTraitsCyberMitigationAudit : ExchangeTerm { :>> exchangeFormat = "SPECTRA CSV 1.0 beta 1"; :>> exchangeColumn = "Units.Traits"; :>> kindName = "CyberMitigation"; :>> attributeValue = "CyberControlKind::audit"; :>> exchangeValue = "AuditMechanism"; }
    part spectraUnitsTraitsCyberMitigationMonitoring : ExchangeTerm { :>> exchangeFormat = "SPECTRA CSV 1.0 beta 1"; :>> exchangeColumn = "Units.Traits"; :>> kindName = "CyberMitigation"; :>> attributeValue = "CyberControlKind::monitoring"; :>> exchangeValue = "MonitoringMechanism"; }
    part spectraUnitsTraitsCyberMitigationEncryption : ExchangeTerm { :>> exchangeFormat = "SPECTRA CSV 1.0 beta 1"; :>> exchangeColumn = "Units.Traits"; :>> kindName = "CyberMitigation"; :>> attributeValue = "CyberControlKind::encryption"; :>> exchangeValue = "Crypto"; }
    part spectraDatatypesCategoryMemoItem : ExchangeTerm { :>> exchangeFormat = "SPECTRA CSV 1.0 beta 1"; :>> exchangeColumn = "Datatypes.Category"; :>> kindName = "MemoItem"; :>> exchangeValue = "Information"; }
    part spectraDatatypesCategoryLogicalExchangeItemEnergy : ExchangeTerm { :>> exchangeFormat = "SPECTRA CSV 1.0 beta 1"; :>> exchangeColumn = "Datatypes.Category"; :>> kindName = "LogicalExchangeItem"; :>> attributeValue = "FlowContentKind::energy"; :>> exchangeValue = "Resource"; }
    part spectraDatatypesCategoryInterfaceItemEnergy : ExchangeTerm { :>> exchangeFormat = "SPECTRA CSV 1.0 beta 1"; :>> exchangeColumn = "Datatypes.Category"; :>> kindName = "InterfaceItem"; :>> attributeValue = "InterfaceItemKind::energy"; :>> exchangeValue = "Resource"; }
    part spectraDatatypesCategoryLogicalExchangeItemMaterial : ExchangeTerm { :>> exchangeFormat = "SPECTRA CSV 1.0 beta 1"; :>> exchangeColumn = "Datatypes.Category"; :>> kindName = "LogicalExchangeItem"; :>> attributeValue = "FlowContentKind::material"; :>> exchangeValue = "Resource"; }
    part spectraDatatypesCategoryInterfaceItemMaterial : ExchangeTerm { :>> exchangeFormat = "SPECTRA CSV 1.0 beta 1"; :>> exchangeColumn = "Datatypes.Category"; :>> kindName = "InterfaceItem"; :>> attributeValue = "InterfaceItemKind::material"; :>> exchangeValue = "Resource"; }
    part spectraDatatypesCategoryLogicalExchangeItemFluid : ExchangeTerm { :>> exchangeFormat = "SPECTRA CSV 1.0 beta 1"; :>> exchangeColumn = "Datatypes.Category"; :>> kindName = "LogicalExchangeItem"; :>> attributeValue = "FlowContentKind::fluid"; :>> exchangeValue = "Resource"; }
    part spectraDatatypesCategoryInterfaceItemFluid : ExchangeTerm { :>> exchangeFormat = "SPECTRA CSV 1.0 beta 1"; :>> exchangeColumn = "Datatypes.Category"; :>> kindName = "InterfaceItem"; :>> attributeValue = "InterfaceItemKind::fluid"; :>> exchangeValue = "Resource"; }
    part spectraDatatypesCategoryLogicalExchangeItemMechanicalForce : ExchangeTerm { :>> exchangeFormat = "SPECTRA CSV 1.0 beta 1"; :>> exchangeColumn = "Datatypes.Category"; :>> kindName = "LogicalExchangeItem"; :>> attributeValue = "FlowContentKind::mechanicalForce"; :>> exchangeValue = "Resource"; }
    part spectraDatatypesCategoryInterfaceItemMechanicalForce : ExchangeTerm { :>> exchangeFormat = "SPECTRA CSV 1.0 beta 1"; :>> exchangeColumn = "Datatypes.Category"; :>> kindName = "InterfaceItem"; :>> attributeValue = "InterfaceItemKind::mechanicalForce"; :>> exchangeValue = "Resource"; }
    part spectraDatatypesCategoryInterfaceItemSignal : ExchangeTerm { :>> exchangeFormat = "SPECTRA CSV 1.0 beta 1"; :>> exchangeColumn = "Datatypes.Category"; :>> kindName = "InterfaceItem"; :>> attributeValue = "InterfaceItemKind::signal"; :>> exchangeValue = "Signal"; }
    part spectraDatatypesTraitsLogicalExchangeItemCommand : ExchangeTerm { :>> exchangeFormat = "SPECTRA CSV 1.0 beta 1"; :>> exchangeColumn = "Datatypes.Traits"; :>> kindName = "LogicalExchangeItem"; :>> attributeValue = "FlowContentKind::command"; :>> exchangeValue = "Command"; }
    part spectraDatatypesTraitsLogicalExchangeItemStatus : ExchangeTerm { :>> exchangeFormat = "SPECTRA CSV 1.0 beta 1"; :>> exchangeColumn = "Datatypes.Traits"; :>> kindName = "LogicalExchangeItem"; :>> attributeValue = "FlowContentKind::status"; :>> exchangeValue = "Status"; }
    part spectraDatatypesTraitsLogicalExchangeItemMeasurement : ExchangeTerm { :>> exchangeFormat = "SPECTRA CSV 1.0 beta 1"; :>> exchangeColumn = "Datatypes.Traits"; :>> kindName = "LogicalExchangeItem"; :>> attributeValue = "FlowContentKind::measurement"; :>> exchangeValue = "SensorData"; }
    part spectraDatatypesTraitsLogicalExchangeItemAlarm : ExchangeTerm { :>> exchangeFormat = "SPECTRA CSV 1.0 beta 1"; :>> exchangeColumn = "Datatypes.Traits"; :>> kindName = "LogicalExchangeItem"; :>> attributeValue = "FlowContentKind::alarm"; :>> exchangeValue = "Alert"; }
    part spectraDatatypesTraitsLogicalExchangeItemConfiguration : ExchangeTerm { :>> exchangeFormat = "SPECTRA CSV 1.0 beta 1"; :>> exchangeColumn = "Datatypes.Traits"; :>> kindName = "LogicalExchangeItem"; :>> attributeValue = "FlowContentKind::configuration"; :>> exchangeValue = "Configuration"; }
    part spectraDatatypesTraitsInterfaceItemCommand : ExchangeTerm { :>> exchangeFormat = "SPECTRA CSV 1.0 beta 1"; :>> exchangeColumn = "Datatypes.Traits"; :>> kindName = "InterfaceItem"; :>> attributeValue = "InterfaceItemKind::command"; :>> exchangeValue = "Command"; }
    part spectraDatatypesTraitsCybersecurityAssetCredential : ExchangeTerm { :>> exchangeFormat = "SPECTRA CSV 1.0 beta 1"; :>> exchangeColumn = "Datatypes.Traits"; :>> kindName = "CybersecurityAsset"; :>> attributeValue = "AssetKind::credential"; :>> exchangeValue = "Credential"; }
    part spectraDatatypesTraitsCybersecurityAssetConfiguration : ExchangeTerm { :>> exchangeFormat = "SPECTRA CSV 1.0 beta 1"; :>> exchangeColumn = "Datatypes.Traits"; :>> kindName = "CybersecurityAsset"; :>> attributeValue = "AssetKind::configuration"; :>> exchangeValue = "Configuration"; }
    part spectraDatatypesTraitsCybersecurityAssetAuditRecord : ExchangeTerm { :>> exchangeFormat = "SPECTRA CSV 1.0 beta 1"; :>> exchangeColumn = "Datatypes.Traits"; :>> kindName = "CybersecurityAsset"; :>> attributeValue = "AssetKind::auditRecord"; :>> exchangeValue = "AuditRecord"; }
    part spectraDatatypesTraitsCybersecurityAssetSoftware : ExchangeTerm { :>> exchangeFormat = "SPECTRA CSV 1.0 beta 1"; :>> exchangeColumn = "Datatypes.Traits"; :>> kindName = "CybersecurityAsset"; :>> attributeValue = "AssetKind::software"; :>> exchangeValue = "ArtifactImage"; }
    part spectraDatatypesDomainCybersecurityAssetApplication : ExchangeTerm { :>> exchangeFormat = "SPECTRA CSV 1.0 beta 1"; :>> exchangeColumn = "Datatypes.Domain"; :>> kindName = "CybersecurityAsset"; :>> attributeValue = "InformationDomainKind::application"; :>> exchangeValue = "Application"; }
    part spectraDatatypesDomainCybersecurityAssetSecurity : ExchangeTerm { :>> exchangeFormat = "SPECTRA CSV 1.0 beta 1"; :>> exchangeColumn = "Datatypes.Domain"; :>> kindName = "CybersecurityAsset"; :>> attributeValue = "InformationDomainKind::security"; :>> exchangeValue = "Security"; }
    part spectraDatatypesDomainCybersecurityAssetMaintenance : ExchangeTerm { :>> exchangeFormat = "SPECTRA CSV 1.0 beta 1"; :>> exchangeColumn = "Datatypes.Domain"; :>> kindName = "CybersecurityAsset"; :>> attributeValue = "InformationDomainKind::maintenance"; :>> exchangeValue = "Maintenance"; }
    part spectraDatatypesDomainCybersecurityAssetCarrier : ExchangeTerm { :>> exchangeFormat = "SPECTRA CSV 1.0 beta 1"; :>> exchangeColumn = "Datatypes.Domain"; :>> kindName = "CybersecurityAsset"; :>> attributeValue = "InformationDomainKind::carrier"; :>> exchangeValue = "Carrier"; }
    part spectraDatatypesImpactLevelCybersecurityAssetLow : ExchangeTerm { :>> exchangeFormat = "SPECTRA CSV 1.0 beta 1"; :>> exchangeColumn = "Datatypes.ImpactLevel"; :>> kindName = "CybersecurityAsset"; :>> attributeValue = "SecurityNeedKind::low"; :>> exchangeValue = "Low"; }
    part spectraDatatypesImpactLevelCybersecurityAssetMedium : ExchangeTerm { :>> exchangeFormat = "SPECTRA CSV 1.0 beta 1"; :>> exchangeColumn = "Datatypes.ImpactLevel"; :>> kindName = "CybersecurityAsset"; :>> attributeValue = "SecurityNeedKind::medium"; :>> exchangeValue = "Moderate"; }
    part spectraDatatypesImpactLevelCybersecurityAssetHigh : ExchangeTerm { :>> exchangeFormat = "SPECTRA CSV 1.0 beta 1"; :>> exchangeColumn = "Datatypes.ImpactLevel"; :>> kindName = "CybersecurityAsset"; :>> attributeValue = "SecurityNeedKind::high"; :>> exchangeValue = "High"; }
    part spectraDatatypesImpactLevelCybersecurityAssetVeryHigh : ExchangeTerm { :>> exchangeFormat = "SPECTRA CSV 1.0 beta 1"; :>> exchangeColumn = "Datatypes.ImpactLevel"; :>> kindName = "CybersecurityAsset"; :>> attributeValue = "SecurityNeedKind::veryHigh"; :>> exchangeValue = "VeryHigh"; }
    part spectraDatatypesImpactLevelSecurityPropertyLow : ExchangeTerm { :>> exchangeFormat = "SPECTRA CSV 1.0 beta 1"; :>> exchangeColumn = "Datatypes.ImpactLevel"; :>> kindName = "SecurityProperty"; :>> attributeValue = "CriticalityKind::low"; :>> exchangeValue = "Low"; }
    part spectraDatatypesImpactLevelSecurityPropertyMedium : ExchangeTerm { :>> exchangeFormat = "SPECTRA CSV 1.0 beta 1"; :>> exchangeColumn = "Datatypes.ImpactLevel"; :>> kindName = "SecurityProperty"; :>> attributeValue = "CriticalityKind::medium"; :>> exchangeValue = "Moderate"; }
    part spectraDatatypesImpactLevelSecurityPropertyHigh : ExchangeTerm { :>> exchangeFormat = "SPECTRA CSV 1.0 beta 1"; :>> exchangeColumn = "Datatypes.ImpactLevel"; :>> kindName = "SecurityProperty"; :>> attributeValue = "CriticalityKind::high"; :>> exchangeValue = "High"; }
    part spectraDatatypesImpactLevelSecurityPropertyCatastrophic : ExchangeTerm { :>> exchangeFormat = "SPECTRA CSV 1.0 beta 1"; :>> exchangeColumn = "Datatypes.ImpactLevel"; :>> kindName = "SecurityProperty"; :>> attributeValue = "CriticalityKind::catastrophic"; :>> exchangeValue = "VeryHigh"; }
    part spectraChannelsCategoryNetworkMedium : ExchangeTerm { :>> exchangeFormat = "SPECTRA CSV 1.0 beta 1"; :>> exchangeColumn = "Channels.Category"; :>> kindName = "NetworkMedium"; :>> exchangeValue = "Network"; }
    part spectraAssembliesCategoryTrustBoundary : ExchangeTerm { :>> exchangeFormat = "SPECTRA CSV 1.0 beta 1"; :>> exchangeColumn = "Assemblies.Category"; :>> kindName = "TrustBoundary"; :>> exchangeValue = "Group"; }
    part spectraAgentsCategoryUser : ExchangeTerm { :>> exchangeFormat = "SPECTRA CSV 1.0 beta 1"; :>> exchangeColumn = "Agents.Category"; :>> kindName = "User"; :>> exchangeValue = "Operator"; }
    part spectraAttackersCategoryThreatActor : ExchangeTerm { :>> exchangeFormat = "SPECTRA CSV 1.0 beta 1"; :>> exchangeColumn = "Attackers.Category"; :>> kindName = "ThreatActor"; :>> exchangeValue = "Attacker"; }
}
