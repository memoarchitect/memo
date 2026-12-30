package memo_rules_ontology_diagrams {
    private import ScalarValues::*;
    private import memo_core_consistency_rules::*;
    private import memo_core_enumerations_core::*;
    private import memo_core_elements::*;

    // ─── Views and viewpoints ───────────────────────────────────────────

    // ISO 42010 conformance is many-to-many, but never empty: `MemoView.viewpointDefinition` is `[1..*]`. A view
    // that traces to a viewpoint is filed under it in Architect; one that traces to none has nowhere to be found.
    constraint def ViewTracesToViewpointRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-092"; }
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "MemoView";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "Every view traces to at least one viewpoint (ISO/IEC/IEEE 42010): the viewpoint says what the view is for and who reads it. A view with none cannot be filed under a viewpoint, so Architect lists it as uncategorised.";
        attribute predicateExpression = "attributes.viewpointDefinition != ''";
        constraint { true }

    }

    // ─── A block diagram belongs to one part ─────────────────────────────
    //
    // The link is `subjectElement` on the view, and it names one part: for a
    // block definition diagram the root of the tree, for an internal block
    // diagram the part whose inside is shown. The other parts drawn are what
    // the view exposes and are not linked one by one. A part beside it, such as
    // an external system at the boundary, is drawn the same way and is not a
    // second link. A view that states none and exposes one part, with or without
    // that part's contents, is linked to that part. A part is a usage or a
    // definition. A package is not a link: what it holds changes, and a reader
    // who opens the part cannot find the diagram. Each of these rules judges the views whose closest notation
    // is its `appliesTo`, so a parametric view is judged by neither.
    constraint def InternalBlockViewHasOnePartRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-147"; }
        attribute tailoring = RuleTailoringKind::methodology;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "MemoInternalBlockView";
        attribute evaluator = "views";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "An internal block diagram shows the inside of one part. A diagram linked to no part floats: nobody who opens the part finds it.";
        attribute predicateExpression = "linkedToOnePart";
        constraint { true }
    }
    constraint def BlockDefinitionViewHasOnePartRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-148"; }
        attribute tailoring = RuleTailoringKind::methodology;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "MemoBlockDefinitionView";
        attribute evaluator = "views";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "A block definition diagram shows what one part is made of. A diagram linked to no part floats: nobody who opens the part finds it. A tree of functions is a functional tree view.";
        attribute predicateExpression = "linkedToOnePart";
        constraint { true }
    }
}
