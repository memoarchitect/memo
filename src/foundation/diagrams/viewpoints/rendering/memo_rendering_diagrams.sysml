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
package memo_viewpoints_rendering_diagrams {
    private import ScalarValues::*;

    private import memo_core_elements::*;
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
    //
    // Where several kinds share a word, `importDefault` marks the one an import
    // makes of it. Where none is marked, the import reports the word instead.
    part def ExchangeTerm :> MemoPart {
        @MemoIdentity { :>> label = "Exchange term"; }
        attribute exchangeFormat : String;
        attribute exchangeColumn : String;
        attribute kindName : String;
        attribute attributeValue : String[0..1];
        attribute exchangeValue : String;
        attribute importDefault : Boolean[0..1];
    }

    // Where one field of another format comes from: the mapping between MEMO and
    // that format, read by an export, by an import and by the documentation.
    //
    // `exchangeColumn` is the table and the column, `Units.Traits`. The fields
    // are declared in the order the format has them. `sourceFeature` names the
    // MEMO kind, relation or `Kind.feature` that states the value; where there
    // are several, `derivation` says how they are combined. A field that is
    // worked out has only a `derivation`. The words a kind or value turns into
    // are its `ExchangeTerm`s for the same column. A field that is not filled
    // says why in `blankReason`, so nothing is guessed. `importedKind`, on the
    // field that names a row, is what an import makes of a row whose own words
    // do not say more. `addedColumn` marks a column, or every
    // column of a table, that the format does not have.
    part def ExchangeField :> MemoPart {
        @MemoIdentity { :>> label = "Exchange field"; }
        attribute exchangeFormat : String;
        attribute exchangeColumn : String;
        attribute sourceFeature : String[0..*];
        attribute derivation : String[0..1];
        attribute importedKind : String[0..1];
        attribute blankReason : String[0..1];
        attribute addedColumn : Boolean[0..1];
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

    part explorerMethodologyDefinitionsClassification : ExplorerClassification {
        @MemoIdentity { :>> providedId = "EXPL-030"; :>> label = "methodologyDefinitionsExplorerClassification"; }
        attribute :>> sourceNamespace = "methodology/definitions";
        attribute :>> explorerDomain = "methodology";
        attribute :>> explorerGroup = "methodology";
    }

    part explorerQualityGatesClassification : ExplorerClassification {
        @MemoIdentity { :>> providedId = "EXPL-033"; :>> label = "qualityGatesExplorerClassification"; }
        attribute :>> sourceNamespace = "quality_gates";
        attribute :>> explorerDomain = "assurance";
        attribute :>> explorerGroup = "evidence";
    }

    part explorerDescriptionClassification : ExplorerClassification {
        @MemoIdentity { :>> providedId = "EXPL-034"; :>> label = "architectureDescriptionExplorerClassification"; }
        attribute :>> sourceNamespace = "description";
        attribute :>> explorerDomain = "architecture";
        attribute :>> explorerGroup = "operational";
    }

    // ── Enumeration labels ───────────────────────────────────────
    // Seeded with the three status enums. `StatusKind` is the standard
    // ModelingMetadata one and is seeded first because its members are
    // abbreviations no reader expands on sight; it tracks whether a
    // question about an element is settled, which is orthogonal to
    // `ElementStatusKind` tracking where the element sits in its
    // controlled lifecycle. An element can be released and still carry a
    // tbr on one unresolved value.

    part kindMemoUseCaseRendering : KindRendering { :>> kindName = "MemoUseCase"; :>> kindColor = "#0D54A8"; }
    // Requirements
    part kindMemoRequirementElementRendering : KindRendering { :>> kindName = "MemoRequirementElement"; :>> kindColor = "#E54D1F"; }
    part kindRequirementDriverRendering : KindRendering { :>> kindName = "RequirementDriver"; :>> kindColor = "#E54D1F"; }
    // Interfaces
    part kindMemoInterfaceRendering : KindRendering { :>> kindName = "MemoInterface"; :>> kindColor = "#00695C"; }
    part kindMemoPortRendering : KindRendering { :>> kindName = "MemoPort"; :>> kindColor = "#00695C"; }
    part kindInterfaceElementRendering : KindRendering { :>> kindName = "InterfaceElement"; :>> kindColor = "#00695C"; }
    // Verification
    part kindMemoVerificationCaseRendering : KindRendering { :>> kindName = "MemoVerificationCase"; :>> kindColor = "#D47B0C"; }
    part kindMemoEvidenceRendering : KindRendering { :>> kindName = "MemoEvidence"; :>> kindColor = "#C87307"; }
    // Documents and records
    part kindMemoArtifactRendering : KindRendering { :>> kindName = "MemoArtifact"; :>> kindColor = "#559E22"; }
}
