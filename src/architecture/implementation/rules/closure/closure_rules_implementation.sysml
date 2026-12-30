package memo_rules_closure_implementation {
    private import ScalarValues::*;
    private import memo_core_consistency_rules::*;
    private import memo_core_enumerations_core::*;
    private import memo_core_elements::*;
    private import memo_artifacts_standards_traceability::EnforcesClause;
    private import memo_artifacts_standards_fda_cybersecurity::*;
    private import memo_artifacts_standards_iec_62304::*;
    private import memo_artifacts_standards_iec_62366_1::*;
    private import memo_artifacts_standards_iso_13485::*;
    private import memo_artifacts_standards_iso_14971::*;

    // CR-MED-012 (RequirementIdMustBeUnique) is intentionally omitted from the native
    // constraint set: cross-element uniqueness is not a single-subject predicate and
    // cannot be expressed as a `constraint { … }` body over one Requirement.
    // It remains an engine-level check.
    // Do not reintroduce the `predicate="uniqueAttribute"` part.

    // ─── Architecture Layer Rules ────────────────────────────────────────

    constraint def SwComponentSafetyClassRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-MED-020"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::medicalDevice;
        attribute obligation = RuleObligationKind::required;
        attribute appliesTo = "SoftwareModule";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "IEC 62304 requires safety classification for all software items.";
        attribute predicateExpression = "(conformsTo(SOUPSoftwareModule) and upstream(composes)->exists(conformsTo(SOUPSoftwareModule))) or (conformsTo(SOUPSoftwareModule) and isDefinition == 'true' and typedUsages->notEmpty()) or (attributes.safetyClass != '')";
        constraint { true }
    }
    #EnforcesClause dependency from SwComponentSafetyClassRule to iec62304::iec62304Clause4::iec62304Clause4_3;

    constraint def SwComponentReqRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-MED-021"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::medicalDevice;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "SoftwareModule";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "Software items shall be linked to their requirements per IEC 62304.";
        attribute predicateExpression = "(conformsTo(SOUPSoftwareModule) and upstream(composes)->exists(conformsTo(SOUPSoftwareModule))) or (conformsTo(SOUPSoftwareModule) and isDefinition == 'true' and typedUsages->notEmpty()) or (satisfiedBy->size() >= 1)";
        constraint { true }
    }

    // ─── Conditional Rules ───────────────────────────────────────────────

    constraint def SafetyClassCVerificationRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-MED-101"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::medicalDevice;
        attribute obligation = RuleObligationKind::required;
        attribute appliesTo = "SoftwareModule";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "IEC 62304 requires rigorous verification for Class C software.";
        attribute predicateExpression = "not(attributes.safetyClass == 'C') or verifiedBy->size() >= 1";
        // To confirm: inferred: 5.5.4 and 5.5.5 are the unit verification clauses that Class C adds to; confirm.
        constraint { true }
    }
    #EnforcesClause dependency from SafetyClassCVerificationRule to iec62304::iec62304Clause5::iec62304Clause5_5::iec62304Clause5_5_4, iec62304::iec62304Clause5::iec62304Clause5_5::iec62304Clause5_5_5;

    // ─── UI Layout Rules ─────────────────────────────────────────────────
    //
    // Traceability only: every part of a screen must have a design record
    // behind it, and captured evidence must say where it came from.
    //
    // Scope is traceability, not geometry. Layout correctness (child within
    // parent, inline siblings disjoint) is checked where the geometry is drawn,
    // in the renderer: a pairwise sibling comparison has no KerML constraint
    // form, since the evaluator has no Real literal and binds one implicit
    // subject per quantifier.

    // A UI element must satisfy a requirement or trigger an action unless
    // its formKind is explicitly decoration. An unclassified element must
    // also have a design link.
    constraint def UiElementDesignRecordRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-MED-110"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "UIElement";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "Every functional UI element must have a design record — a requirement it satisfies or an action it triggers. Elements with formKind `decoration` are chrome and are exempt.";
        attribute predicateExpression = "attributes.formKind == 'decoration' or satisfiedBy->size() >= 1 or elementTriggersAction->size() >= 1";
        constraint { true }
    }

    // Interactive UI is where use error happens (IEC 62366-1), so a control
    // that reaches no system function is either dead UI or unmodelled UI.
    // The interactive-form restriction lives in the predicate because it spans
    // several enum values.
    constraint def ControlInvokesFunctionRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-MED-111"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "UIElement";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "An interactive UI element (button, selector, slider, field) should trigger a UIAction that invokes a system function; otherwise the control's purpose is not in the model. Physical controls are OperatorInterfaceElement and are covered separately.";
        attribute predicateExpression = "not(formKind == 'button' or formKind == 'selector' or formKind == 'slider' or formKind == 'field') or elementTriggersAction->size() >= 1";
        constraint { true }
    }

    // A screen capture must identify the software build it documents so
    // reviewers can determine which interface version the image represents.
    constraint def ScreenCaptureProvenanceRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-MED-113"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "ScreenCapture";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "A screen capture used as design or usability evidence must identify the build it was taken from and hash the image bytes, or it cannot be relied on in the DHF.";
        attribute predicateExpression = "attributes.capturedBuild != '' and attributes.imageHash != ''";
        constraint { true }
    }

    // A project extends a SOUP item or a SOUP version with its own attributes by specializing the kind.
    // The rules judge the items typed by that kind, not the kind itself.
    constraint def SoupAnomaliesRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-MED-015"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::medicalDevice;
        attribute obligation = RuleObligationKind::required;
        attribute appliesTo = "SOUPVersion";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "The published anomaly list of a SOUP item is evaluated for anomalies that could lead to a hazardous situation. The list differs by version, so the result is recorded on each version that a release contains. A version that no release contains is not judged, nor is a version of an item that states the review is not required and, in its risk acceptance, why.";
        attribute predicateExpression = "upstream(contains)->isEmpty() or attributes.knownAnomalies != '' or (downstream(releaseOf)->notEmpty() and downstream(releaseOf)->forAll(attributes.anomalyReviewRequired == 'false' and attributes.riskAcceptance != ''))";
        constraint { true }
    }
    #EnforcesClause dependency from SoupAnomaliesRule to iec62304::iec62304Clause7::iec62304Clause7_1::iec62304Clause7_1_3;

    constraint def SoupIdentifiedRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-MED-016"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::medicalDevice;
        attribute obligation = RuleObligationKind::required;
        attribute appliesTo = "SOUPSoftwareModule";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "A SOUP item is identified under configuration management by its title, manufacturer and version, so a SOUP item states a vendor and has at least one SOUP version, each stating the supplier's version as its revision. A component nested in a SOUP item is identified by the item that holds it.";
        attribute predicateExpression = "upstream(composes)->exists(conformsTo(SOUPSoftwareModule)) or (isDefinition == 'true' and typedUsages->notEmpty()) or (attributes.supplier != '' and upstream(releaseOf)->notEmpty() and upstream(releaseOf)->forAll(conformsTo(SOUPVersion) and attributes.revision != ''))";
        constraint { true }
    }
    #EnforcesClause dependency from SoupIdentifiedRule to iec62304::iec62304Clause8::iec62304Clause8_1::iec62304Clause8_1_2;

    constraint def SoupRequirementRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-MED-017"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::medicalDevice;
        attribute obligation = RuleObligationKind::required;
        attribute appliesTo = "SOUPSoftwareModule";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "The functional and performance a software item needs from a SOUP item are stated as requirements, so a SOUP item, a component of it, or a function allocated to it satisfies at least one requirement.";
        attribute predicateExpression = "upstream(composes)->exists(conformsTo(SOUPSoftwareModule)) or (isDefinition == 'true' and typedUsages->notEmpty()) or satisfiedBy->size() >= 1 or downstream(composes)->exists(satisfiedBy->size() >= 1) or upstream(allocatedTo)->exists(satisfiedBy->size() >= 1)";
        constraint { true }
    }
    #EnforcesClause dependency from SoupRequirementRule to iec62304::iec62304Clause5::iec62304Clause5_3::iec62304Clause5_3_3;

    constraint def ApiCallTracedRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-MED-117"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::medicalDevice;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "APICall";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "An API call names the SOUP versions it was checked against, and is performed by a SOUP function, which is a component function allocated to a SOUP item or a component of it. Without a version, a new version of the item does not show which calls it affects. Without a function, nothing says what the call is for.";
        attribute predicateExpression = "isDefinition == 'true' or (downstream(callsVersion)->notEmpty() and downstream(callsVersion)->forAll(conformsTo(SOUPVersion)) and upstream(performs)->exists(conformsTo(ComponentFunction) and downstream(allocatedTo)->exists(conformsTo(SOUPSoftwareModule))))";
        constraint { true }
    }

    // `contains` is one hop here, not `upstream`: a system of systems release contains system releases, and
    // two systems may carry different versions.
    constraint def ReleaseOneSoupVersionRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-MED-115"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::medicalDevice;
        attribute obligation = RuleObligationKind::required;
        attribute appliesTo = "ReleaseRecord";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "A release that contains two versions of one SOUP item does not say which one it is built with, so a release contains at most one version of each SOUP item directly.";
        attribute predicateExpression = "allOfKind(\"SOUPSoftwareModule\")->forAll(upstream(releaseOf)->select(contains->exists(id == subject.id))->size() <= 1)";
        constraint { true }
    }
    #EnforcesClause dependency from ReleaseOneSoupVersionRule to iec62304::iec62304Clause8::iec62304Clause8_1::iec62304Clause8_1_2;

    constraint def UnitDecompositionRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-MED-018"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::medicalDevice;
        attribute obligation = RuleObligationKind::required;
        attribute appliesTo = "SoftwareModule";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "A software item of safety class B or C is subdivided into software units, so such an item contains at least one module of kind unit.";
        attribute predicateExpression = "not(attributes.moduleKind == 'item' and (attributes.safetyClass == 'B' or attributes.safetyClass == 'C')) or downstream(composes)->exists(attributes.moduleKind == 'unit')";
        constraint { true }
    }
    #EnforcesClause dependency from UnitDecompositionRule to iec62304::iec62304Clause5::iec62304Clause5_4::iec62304Clause5_4_1;
}
