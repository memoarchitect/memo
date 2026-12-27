// MEMO's ISO/IEC/IEEE 42010 view apparatus, built on native SysML v2 — which
// already models the whole stack: a View conforms to a Viewpoint, a Viewpoint
// frames Concerns, Concerns are held by Stakeholders. MemoView extends the
// native Views::View. Concerns are the native `concern def`; stakeholders are
// native stakeholder memberships (any Part in the stakeholder role); MEMO adds
// only the medical-device attributes on top, never a parallel type.
package memo_viewpoints_definitions {
    private import ScalarValues::*;

    private import memo_core_common::*;
    private import memo_core_enumerations::*;
    private import memo_core_dimensions::*;
    private import memo_core_terminology::*;
    private import memo_core_relationships::*;
    private import memo_viewpoints_stakeholders_concerns::*;

    // A kind of viewpoint a project sorts its viewpoints into (global, feature,
    // ...). The category names the family its viewpoints' ids belong to:
    // a viewpoint in it is `<idPrefix>-<idCode>` (`VPF-PACING`). Architect
    // shows one section per category, under its label, in `order`.
    part def MemoViewpointCategory :> MemoPart {
        @MemoIdentity { :>> label = "Viewpoint category"; }
        attribute idPrefix : String;
        attribute order : Integer[0..1];
    }

    // Extends the native SysML viewpoint (Views::ViewpointCheck, a
    // RequirementCheck whose subject is a View) with MEMO's catalog
    // attributes. Identity comes from the `@MemoIdentity` metadata carrier
    // rather than a re-declared core: a viewpoint is native requirement-family,
    // not a MemoPart, and metadata crosses metaclasses where inheritance cannot.
    viewpoint def MemoViewpoint :> Views::ViewpointCheck {
        @MemoIdentity { :>> label = "Viewpoint"; }
        attribute status : ElementStatusKind;
        attribute lifecycleState : LifecycleStateKind;
        attribute realizationStage : RealizationStageKind[0..1];
        attribute crossCuttingConcerns : CrossCuttingConcernKind[0..*];
        attribute applicableStandards : ExternalReference[0..*];
        attribute codes : TerminologyCode[0..*];
        attribute purpose : String;
        /**
         * Who the viewpoint is written for, and what it frames for them.
         *
         * References, not enum literals. A stakeholder and a concern are
         * elements with ids — citable in a review, traceable from a
         * requirement, and extensible by a project without editing the
         * ontology, which `AudienceKind` and `ConcernKind` were not.
         */
        // Redefines the standard library's `RequirementCheck::stakeholders`,
        // which a viewpoint inherits through `ViewpointCheck`.
        ref memoStakeholders :>> stakeholders : MemoStakeholder[0..*];
        attribute stage : WorkflowStageKind;
        attribute abstractionLevel : String;
        attribute outputKind : ViewOutputKind[*];
        attribute presentationKind : PresentationKind[*];
        ref framedConcerns : MemoConcern[*];
        // A viewpoint identifies stakeholders, the concerns it frames, and the
        // views that conform to it — ISO/IEC/IEEE 42010, and nothing further.
        // What a view shows is the view's to say, through its own expose
        // members and selectionQuery.
        attribute extendsViewpointIds : String[*];
        attribute userExtensible : Boolean;
        // The category this viewpoint belongs to, and its code within it: its
        // id is the category's `idPrefix`, a hyphen and `idCode`. A viewpoint
        // declared inside another takes its parent's category when it names
        // none. A code is letters, digits and hyphens, once per category.
        ref category : MemoViewpointCategory[0..1];
        attribute idCode : String[0..1];
        // Optional navigation grouping interpreted by Memo Architect.
        attribute group : String;
        // Explorer placement follows the MEMO V-model: Architecture is read
        // top-to-bottom; Assurance is read left-to-right.
        attribute explorerLane : String;
        attribute explorerOrder : Integer;
        // default diagram kind for a catalog viewpoint (optional)
        attribute defaultViewKind : DiagramViewKind[0..1];
    }

    part def ViewRule specializes MemoPart {
        @MemoIdentity { :>> label = "View rule"; }
        attribute elementTypeName : String;
        attribute relationTypeName : String;
        attribute strength : RuleStrengthKind;
        attribute rationaleText : String;
    }

    part def ViewSelectionQuery specializes MemoPart {
        @MemoIdentity { :>> label = "View selection query"; }
        attribute includeElementKinds : String[*];
        attribute includeElementIds : String[*];
        attribute includeRelationshipKinds : String[*];
        attribute includeLayers : String[*];
        attribute includeConcerns : ConcernKind[*];
        attribute includeStatusTags : String[*];
        attribute selectionExpression : String;
        attribute rationaleText : String;
    }

    // ─── Legends ────────────────────────────────────────────────────────
    //
    // A legend maps values of one attribute or enumeration to colours.
    // A view selects one legend to define how those colours are interpreted.
    // Each MemoLegendSwatch records a value, label and colour within that key.
    // The name avoids the reserved SysML keyword entry.
    part def MemoLegendSwatch specializes MemoPart {
        @MemoIdentity { :>> label = "Legend swatch"; }
        /** The value of the legend's attribute or enumeration this entry is for. */
        attribute value : String;
        /** Shown in the key. Defaults to the value when unstated. */
        attribute label : String;
        /** `#RRGGBB`. */
        attribute color : String;
        /** Optional explanation shown beside this entry in the diagram legend key. */
        attribute description : String[0..1];
        /** Optional connector stroke style (`solid`, `dashed`, `dotted`) when colouring connectors. */
        attribute lineStyle : String[0..1];
    }

    part def MemoLegend specializes MemoPart {
        @MemoIdentity { :>> label = "Legend"; }
        /** The attribute whose value each entry names — e.g. "realizationStage". */
        attribute attributeName : String;
        /**
         * An `enum def` whose values each entry names, as an alternative to
         * `attributeName`.
         */
        attribute enumerationName : String;
        /**
         * A value the model derives rather than stores — hierarchy depth, or
         * the element's kind. Use instead of `attributeName` when the thing
         * being coloured is not written on the element.
         */
        attribute derivedFrom : LegendSourceKind[0..1];
        /**
         * Which constructs are coloured. A legend may cover parts and the
         * connections between them, or only one of them. Empty means every
         * construct the legend has an entry for.
         */
        attribute appliesTo : LegendScopeKind[*];
        part swatches : MemoLegendSwatch[*];
    }

    view def MemoView :> Views::View {
        @MemoIdentity { :>> label = "View"; }
        // Identity comes from the `@MemoIdentity` metadata carrier, which
        // annotates any metaclass — so a view stays native SysML without
        // re-declaring an identification core.
        attribute status : ElementStatusKind;
        attribute lifecycleState : LifecycleStateKind;
        attribute realizationStage : RealizationStageKind[0..1];
        attribute crossCuttingConcerns : CrossCuttingConcernKind[0..*];
        attribute concerns : ConcernKind[0..*];
        attribute applicableStandards : ExternalReference[0..*];
        attribute codes : TerminologyCode[0..*];
        attribute outputKind : ViewOutputKind[*];
        attribute presentationKind : PresentationKind[*];
        attribute filterExpression : String;
        attribute queryDescription : String;
        attribute dataSourceDescription : String;
        attribute autoPopulate : Boolean;
        // ISO 42010 conformance is many-to-many: every view has one or more
        // viewpoints, and a viewpoint may be realized by many reusable views.
        ref viewpointDefinition : MemoViewpoint[1..*];
        // Optional grouping within each viewpoint, interpreted by Architect.
        attribute group : String;
        // What the view is about: a part, or a use case.
        ref subjectElement : MemoElement[*];
        ref exposesElement : MemoPart[*];
        ref exposesRelationship : MemoRelationship[*];
        part selectionQuery : ViewSelectionQuery[*];
    }

    view def MemoDiagramView :> MemoView {
        @MemoIdentity { :>> label = "Diagram view"; }
        attribute viewKind : DiagramViewKind;
        attribute diagramKind : MemoDiagramKind[0..1];
        attribute layoutHint : String;
        attribute styleHint : String;
        /**
         * The one legend this view colours by. At most one: colour is a single
         * channel, and a second legend competing for it makes both unreadable.
         * Without one, an element keeps its layer colour.
         */
        ref legend : MemoLegend[0..1];

        // ── What the drawing SHOWS ────────────────────────────────────────
        //
        // These are the view's own statement about what it presents, so they
        // are declared here and not in the layout statements. Those record
        // where boxes were dragged to; whether a drawing names its ports at all
        // is a decision about the view, survives a layout reset, and belongs
        // where the rest of the view's intent is written.
        //
        // Each is optional and the renderer keeps its default when a view says
        // nothing.
        attribute portDisplay : PortDisplayKind[0..1];
        attribute connectionDisplay : ConnectionDisplayKind[0..1];
        /** Name each port on the drawing. Off where the connector label
         *  already carries the same string, as on a ROS pub/sub view where the
         *  port and the topic share a name. */
        attribute showPortText : Boolean[0..1];
        attribute showConnectionText : Boolean[0..1];
        /** Animate direction along connectors. */
        attribute flowAnimation : Boolean[0..1];
        /** Bypass binding/delegation intermediaries and connect directly to underlying endpoints. */
        attribute bypassBindings : Boolean[0..1];
        /** The renderer profile this view opts into, by id. */
        attribute rendererProfile : String[0..1];
        /**
         * The relationships a view of this kind may select (VW-005). A
         * specialization of a named relationship is permitted with it, and a
         * view definition inherits the list until it states its own. A view
         * definition that states none may select any relationship.
         */
        attribute permittedRelationshipKinds : String[*];
        /** The ontology layers whose every relationship is permitted as well. */
        attribute permittedRelationshipLayers : String[*];
    }

    // Specialize a drawing family for a new notation. The family is fixed by
    // its base definition. Browser and tabular presentations do not draw graphs.
    view def MemoGeneralView :> MemoDiagramView {
        @MemoIdentity { :>> label = "General view"; }
        attribute :>> diagramKind = MemoDiagramKind::'general';
        attribute :>> viewKind = DiagramViewKind::general;
    }

    view def MemoTreeView :> MemoDiagramView {
        @MemoIdentity { :>> label = "Tree view"; }
        attribute :>> diagramKind = MemoDiagramKind::'tree';
        attribute :>> viewKind = DiagramViewKind::general;
        attribute :>> permittedRelationshipKinds default = ("Composes", "Specialization", "Subsets");
    }

    view def MemoActivityView :> MemoDiagramView {
        @MemoIdentity { :>> label = "Activity view"; }
        attribute :>> diagramKind = MemoDiagramKind::'activity';
        attribute :>> viewKind = DiagramViewKind::actionflow;
        attribute :>> presentationKind = PresentationKind::activityDiagram;
        attribute :>> permittedRelationshipKinds default = ("Composes", "Performs", "Succession", "flow", "bind", "Subsets", "AllocatedTo");
    }

    view def MemoInternalBlockView :> MemoDiagramView {
        @MemoIdentity { :>> label = "Internal Block view"; }
        attribute :>> diagramKind = MemoDiagramKind::internalBlock;
        attribute :>> viewKind = DiagramViewKind::interconnection;
        attribute :>> presentationKind = PresentationKind::internalDiagram;
        attribute :>> permittedRelationshipKinds default = ("Composes", "Interface", "LogicalConnector", "flow", "connect", "connection", "bind", "binding", "IndependentOf");
        /**
         * The part whose inside the diagram details. Every internal block
         * diagram has exactly one: `ref :>> subjectElement = pump;`. The inner
         * parts, those opened to show their own inside, and other parts beside
         * it are what the view exposes. A diagram that exposes one part and
         * nothing beside it is read as a diagram of that part (CR-ONT-147).
         */
        ref part :>> subjectElement : MemoPart[1];
    }

    /**
     * A system or part opened level by level: the parts it holds, their ports
     * and connections, and the way down into each part. The levels follow
     * containment and `RealizedBy`, so a system leads to the hardware and
     * software that realize it.
     *
     * The view states the part and, when wanted, one structure. The drawing is
     * worked out from the model each time, so the view exposes nothing else
     * and keeps no layout. Use `MemoInternalBlockView` for a drawing that is
     * arranged by hand.
     */
    view def MemoNestedSystemView :> MemoDiagramView {
        @MemoIdentity { :>> label = "Nested System view"; }
        attribute :>> diagramKind = MemoDiagramKind::internalBlock;
        attribute :>> viewKind = DiagramViewKind::interconnection;
        attribute :>> presentationKind = PresentationKind::internalDiagram;
        attribute :>> permittedRelationshipKinds default = ("Composes", "Interface", "LogicalConnector", "flow", "connect", "connection", "bind", "binding", "IndependentOf");
        /**
         * The system or part at the top. Every nested system view has exactly
         * one: `ref :>> subjectElement = pump;`. To start at a part
         * definition, expose that definition and nothing beside it
         * (CR-ONT-150).
         */
        ref part :>> subjectElement : MemoPart[1];
        /** The one structure to show. All of them when unstated. */
        attribute nestedStructure : NestedStructureKind[0..1];
    }

    view def MemoContextView :> MemoDiagramView {
        @MemoIdentity { :>> label = "Context view"; }
        attribute :>> diagramKind = MemoDiagramKind::'context';
        attribute :>> viewKind = DiagramViewKind::general;
        attribute :>> presentationKind = PresentationKind::contextDiagram;
        ref :>> subjectElement[1];
    }

    view def MemoBlockDefinitionView :> MemoTreeView {
        @MemoIdentity { :>> label = "Block Definition view"; }
        /**
         * The part whose make-up the diagram shows: the root of the tree. Every
         * block definition diagram has exactly one:
         * `ref :>> subjectElement = pump;`. The parts below it, at any number
         * of levels, are what the view exposes. A diagram
         * that exposes one part and nothing beside it is read as a diagram of
         * that part (CR-ONT-148). A tree of functions is a
         * `MemoFunctionalTreeView`.
         */
        ref part :>> subjectElement : MemoPart[1];
    }

    view def MemoFunctionalTreeView :> MemoTreeView {
        @MemoIdentity { :>> label = "Functional Tree view"; }
        attribute :>> permittedRelationshipKinds default = ("Composes", "Specialization", "Subsets", "ElementTriggersAction", "Performs", "AllocatedTo");
    }

    view def MemoPackageView :> MemoTreeView {
        @MemoIdentity { :>> label = "Package view"; }
    }

    view def MemoContainmentView :> MemoDiagramView {
        @MemoIdentity { :>> label = "Containment view"; }
        doc /* Groups components into ComponentContainers via GroupedIn and shows container-level interfaces, distinct from parent-child composition (Composes). */
        attribute :>> diagramKind = MemoDiagramKind::internalBlock;
        attribute :>> viewKind = DiagramViewKind::interconnection;
        attribute :>> presentationKind = PresentationKind::internalDiagram;
        attribute :>> permittedRelationshipKinds default = ("Composes", "Interface", "LogicalConnector", "flow", "connect", "connection", "bind", "binding", "IndependentOf", "GroupedIn");
    }

    view def MemoActionFlowView :> MemoActivityView {
        @MemoIdentity { :>> label = "Action Flow view"; }
    }

    view def MemoOperationalFlowView :> MemoActivityView {
        @MemoIdentity { :>> label = "Operational Flow view"; }
    }

    view def MemoFunctionalFlowView :> MemoActivityView {
        @MemoIdentity { :>> label = "Functional Flow view"; }
    }

    view def MemoParametricView :> MemoInternalBlockView {
        @MemoIdentity { :>> label = "Parametric view"; }
    }

    view def MemoRequirementsView :> MemoGeneralView {
        @MemoIdentity { :>> label = "Requirements view"; }
    }

    view def MemoUseCaseView :> MemoGeneralView {
        @MemoIdentity { :>> label = "Use Case view"; }
        attribute :>> permittedRelationshipKinds default = ("ParticipatesIn", "HasSubject", "IncludesStep", "Specialization");
    }

    view def MemoRiskView :> MemoGeneralView {
        @MemoIdentity { :>> label = "Risk view"; }
        attribute :>> permittedRelationshipKinds default = ("TracesRisk", "Mitigates", "Causes", "EstimatedFor", "ReducedBy", "EvaluatedIn", "AssessedAgainst", "WeighedAgainst", "ErrorAtElement", "ControlImplementedBy", "DerivesFrom", "VerifiedBy", "ProducesEvidence", "LeadsToHarm");
        attribute :>> permittedRelationshipLayers default = ("risk");
    }

    view def MemoThreatModelView :> MemoGeneralView {
        @MemoIdentity { :>> label = "Threat Model view"; }
        attribute :>> permittedRelationshipKinds default = ("ThreatenedBy", "Exploits", "RealizedByScenario", "CrossesTrustBoundary", "Mitigates", "DerivesCyberRequirement", "ExposesAsset", "ImpactsSafety", "VerifiedBy");
        attribute :>> permittedRelationshipLayers default = ("cybersecurity");
    }

    view def MemoSequenceView :> MemoDiagramView {
        attribute :>> diagramKind = MemoDiagramKind::'sequence';
        @MemoIdentity { :>> label = "Sequence view"; }
        attribute :>> viewKind = DiagramViewKind::sequence;
        attribute :>> presentationKind = PresentationKind::sequenceDiagram;
        attribute :>> permittedRelationshipKinds default = ("message", "flow", "Succession", "Dependency", "Realizes");
    }

    view def MemoStateTransitionView :> MemoDiagramView {
        attribute :>> diagramKind = MemoDiagramKind::stateMachine;
        @MemoIdentity { :>> label = "State Transition view"; }
        attribute :>> viewKind = DiagramViewKind::statetransition;
        attribute :>> presentationKind = PresentationKind::stateDiagram;
        attribute :>> permittedRelationshipKinds default = ("Composes", "transition", "Succession");
    }

    /**
     * One behavior tree: its root at the top, the children of each node from
     * left to right in the order they are ticked, and the functions its
     * leaves invoke.
     *
     * The view states the tree. The drawing is worked out from the model each
     * time, so the view exposes nothing else and keeps no layout.
     */
    view def MemoBehaviorTreeView :> MemoDiagramView {
        @MemoIdentity { :>> label = "Behavior Tree view"; }
        attribute :>> diagramKind = MemoDiagramKind::'tree';
        attribute :>> viewKind = DiagramViewKind::general;
        attribute :>> presentationKind = PresentationKind::behaviorTree;
        attribute :>> permittedRelationshipKinds default = ("Composes", "Specialization", "Subsets");
        /**
         * The `BehaviorTree` the view draws. Every behavior tree view has
         * exactly one: `ref :>> subjectElement = pump.recover;`. To draw a
         * tree definition, expose that definition and nothing beside it
         * (CR-ONT-151).
         */
        ref action :>> subjectElement : MemoAction[1];
    }

    view def MemoGridView :> MemoDiagramView {
        @MemoIdentity { :>> label = "Grid view"; }
        attribute :>> viewKind = DiagramViewKind::grid;
    }

    view def MemoRequirementsTraceView :> MemoGridView {
        @MemoIdentity { :>> label = "Requirements Trace view"; }
        attribute :>> permittedRelationshipKinds default = ("DerivesFrom", "SatisfiedBy", "VerifiedBy", "Validates", "TestedByUsability", "ProducesEvidence");
        attribute :>> permittedRelationshipLayers default = ("requirements", "verification", "human-factors");
    }

    view def MemoAllocationView :> MemoGridView {
        @MemoIdentity { :>> label = "Allocation view"; }
        attribute :>> permittedRelationshipKinds default = ("AllocatedTo");
    }

    view def MemoFmeaView :> MemoGridView {
        @MemoIdentity { :>> label = "Fmea view"; }
    }

    view def MemoBrowserView :> MemoDiagramView {
        @MemoIdentity { :>> label = "Browser view"; }
        attribute :>> viewKind = DiagramViewKind::browser;
    }

    view def MemoDocumentBackedView :> MemoView {
        @MemoIdentity { :>> label = "Document backed view"; }
        attribute version : String;
        attribute generationRule : String;
        attribute marketScope : String;
    }

    view def MemoDocumentView :> MemoDocumentBackedView {
        @MemoIdentity { :>> label = "Document view"; }
        attribute viewKind : DocumentViewKind;
    }

    part def ViewInclusionRule specializes MemoPart {
        @MemoIdentity { :>> label = "View inclusion rule"; }
        attribute includeElementKinds : String[*];
        attribute includeElementIds : String[*];
        attribute includeRelationshipKinds : String[*];
        attribute includeLayers : String[*];
        attribute includeConcerns : ConcernKind[*];
        attribute selectionExpression : String;
        attribute rationaleText : String;
    }
}
