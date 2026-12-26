// Closure consistency rules. Portable SysML bodies remain literal `true` where
// cross-model navigation is not resolvable by a general SysML compiler; MEMO
// compiles the ontology-owned `predicateExpression` against the semantic model.
package memo_rules_closure {
    private import ScalarValues::*;

    private import memo_core_consistency_rules::*;
    private import memo_core_enumerations::*;

    private import memo_core_common::*;
    private import memo_artifacts_standards_traceability::EnforcesClause;
    private import memo_artifacts_standards_fda_cybersecurity::*;
    private import memo_artifacts_standards_iec_62304::*;
    private import memo_artifacts_standards_iec_62366_1::*;
    private import memo_artifacts_standards_iso_13485::*;
    private import memo_artifacts_standards_iso_14971::*;
    // ─── Risk Layer Rules ────────────────────────────────────────────────

    constraint def HazardMitigationRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-MED-001"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::medicalDevice;
        attribute obligation = RuleObligationKind::required;
        attribute appliesTo = "Hazard";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "ISO 14971 requires each identified hazard to have risk control measures.";
        attribute predicateExpression = "mitigates->size() >= 1";
        constraint { true }
    }
    #EnforcesClause dependency from HazardMitigationRule to iso14971::iso14971Clause7::iso14971Clause7_1;

    constraint def HazardSeverityRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-MED-002"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::medicalDevice;
        attribute obligation = RuleObligationKind::required;
        attribute appliesTo = "Hazard";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "Hazard severity is required for risk estimation per ISO 14971.";
        attribute predicateExpression = "attributes.severity != ''";
        constraint { true }
    }
    #EnforcesClause dependency from HazardSeverityRule to iso14971::iso14971Clause5::iso14971Clause5_5;

    constraint def RiskControlVerificationRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-MED-003"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::medicalDevice;
        attribute obligation = RuleObligationKind::required;
        // Note: ISO 14971:2019 puts verification of the implementation and
        // effectiveness of a risk control measure in 7.2; 7.4 is benefit-risk
        // analysis.
        attribute appliesTo = "RiskControlMeasure";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "Risk controls shall be verified per ISO 14971 clause 7.2.";
        attribute predicateExpression = "verifiedBy->size() >= 1";
        attribute fix = RuleFixKind::createAndLink;
        constraint { true }
    }
    #EnforcesClause dependency from RiskControlVerificationRule to iso14971::iso14971Clause7::iso14971Clause7_2;

    constraint def InitialRiskMatrixRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-MED-004"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::medicalDevice;
        attribute obligation = RuleObligationKind::required;
        // To confirm: inferred from the clause scope, the rule text names no clause; confirm.
        attribute appliesTo = "Risk";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "Pre-mitigation risk must be assessed against a risk acceptability matrix.";
        attribute predicateExpression = "assessedAgainst->size() >= 1";
        attribute fix = RuleFixKind::createAndLink;
        constraint { true }
    }
    #EnforcesClause dependency from InitialRiskMatrixRule to iso14971::iso14971Clause6;

    // ─── Requirements Layer Rules ────────────────────────────────────────

    constraint def SysReqTraceRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-MED-010"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::medicalDevice;
        attribute obligation = RuleObligationKind::required;
        // To confirm: inferred from the clause scope; confirm.
        attribute appliesTo = "Requirement[requirementType=system]";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "Requirements shall be traceable to stakeholder needs per ISO 13485.";
        attribute predicateExpression = "derivesFrom->size() >= 1";
        constraint { true }
    }
    #EnforcesClause dependency from SysReqTraceRule to iso13485::iso13485Clause7::iso13485Clause7_3::iso13485Clause7_3_3;

    constraint def SwReqTraceRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-MED-011"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::medicalDevice;
        attribute obligation = RuleObligationKind::required;
        attribute appliesTo = "Requirement[requirementType=software]";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "Software requirements derive from system requirements per IEC 62304.";
        attribute predicateExpression = "derivesFrom->size() >= 1";
        constraint { true }
    }
    #EnforcesClause dependency from SwReqTraceRule to iec62304::iec62304Clause5::iec62304Clause5_2::iec62304Clause5_2_1;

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

    constraint def LogicalFunctionAllocationRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-MED-022"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "SystemFunction";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "Functions should be allocated to implementation elements. A function definition is a type and is not allocated; its usages are.";
        // A flow's step (`perform action stepN :> fn`) is the function it
        // subsets, placed in a flow: it is allocated where its function is.
        attribute subjectCondition = "not(downstream(subsets)->exists(conformsTo(MemoFunction)))";
        // A system takes its function tree through a FunctionalRoot: that is the
        // root function's allocation.
        attribute predicateExpression = "isDefinition == 'true' or allocatedTo->size() >= 1 or upstream(functionalRoot)->notEmpty()";
        attribute fix = RuleFixKind::allocateTo;
        constraint { true }
    }

    // A function that no edge reaches is not in the chain. It is declared here:
    // scoped by the ontology to the family it is about, tailorable by a
    // methodology, and readable next to the rule that requires the allocation.
    constraint def FunctionInChainRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-MED-023"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "MemoFunction";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "A function participates in the functional chain through a flow or a succession, through the functions it decomposes into, or by being performed — by a functional chain, or by the action that triggers it. One that participates in none of them is unreachable behaviour: nothing triggers it and nothing consumes what it produces.";
        // `downstream` and not a bare `composes`: the relation navigates both
        // ways, so a bare name would exempt every child on the strength of
        // having a parent. A decomposed function participates through its
        // parts; a leaf has to be reached by an edge of its own.
        //
        // `upstream(performs)`: a `perform` IS participation. A functional
        // chain names its steps that way, and a UI action performing a
        // function is what triggers it. Without it the rule reported gpca-pump's
        // startup chain's own two steps, and ui-screen-regions' two functions
        // that a control invokes, as reached by nothing.
        //
        // A step is not a function of its own, and the successions and flows
        // between steps are the chain of the functions they subset.
        attribute subjectCondition = "not(downstream(subsets)->exists(conformsTo(MemoFunction)))";
        attribute predicateExpression = "isDefinition == 'true' or flow->size() >= 1 or succession->size() >= 1 or downstream(composes)->size() >= 1 or upstream(performs)->size() >= 1 or upstream(subsets)->exists(succession->size() >= 1 or flow->size() >= 1)";
        constraint { true }
    }

    // A user need names the user whose need it is. IEC 62366-1's user profile
    // is typed on the User element — population, impairments, training,
    // qualification — so the need points at that element rather than restating
    // any of it in prose.
    constraint def UserNeedIdentifiesUserRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-MED-024"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::medicalDevice;
        attribute obligation = RuleObligationKind::required;
        attribute appliesTo = "Need";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "A user need is a need someone has. Which users a device serves, and what they can be assumed to see, know and do, is the input a usability engineering file is built from (IEC 62366-1 5.1); a need that names no user leaves that input to prose.";
        attribute predicateExpression = "not(needKind == 'user' or needKind == 'clinicalUser' or needKind == 'patientUser') or heldBy->size() >= 1";
        constraint { true }
    }
    #EnforcesClause dependency from UserNeedIdentifiesUserRule to iec62366_1::iec62366_1Clause5::iec62366_1Clause5_1;

    // ─── Verification Layer Rules ────────────────────────────────────────

    constraint def VerificationCaseMethodRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-MED-030"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::medicalDevice;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "VerificationCase";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "Verification method (test, analysis, inspection, demonstration) required per IEC 62304.";
        attribute predicateExpression = "attributes.methodKind != ''";
        constraint { true }
    }

    constraint def VerificationCaseTargetRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-MED-031"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::medicalDevice;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "VerificationCase";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "Verification cases must be linked to verifiable items directly (VerifiedBy) or transitively through exercised functions.";
        attribute predicateExpression = "verifiedBy->size() >= 1 or downstream(exercisesFunction)->size() >= 1 or downstream(performs)->exists(conformsTo(MemoFunction))";
        constraint { true }
    }

    constraint def EvidenceProductionRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-MED-032"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::medicalDevice;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "VerificationCase";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "Verification results should be documented as evidence records.";
        attribute predicateExpression = "producesEvidence->size() >= 1";
        constraint { true }
    }

    constraint def TestRunSingleCaseRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-MED-033"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::medicalDevice;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "TestRun";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "Each test run executes exactly one verification or validation case, linked via ProducesEvidence.";
        attribute predicateExpression = "upstream(producesEvidence)->size() == 1";
        constraint { true }
    }

    constraint def VerificationCaseSampleSizeRationaleRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-MED-034"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::medicalDevice;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "VerificationCase";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "When a verification case states a sample size, it should also state the rationale for that sample size.";
        attribute predicateExpression = "attributes.sampleSize == '' or attributes.sampleSizeRationale != ''";
        constraint { true }
    }

    constraint def VerificationCasePassingRunRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-MED-035"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::medicalDevice;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "VerificationCase";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "A verification case with recorded test runs should have at least one passing test run.";
        attribute predicateExpression = "not(downstream(producesEvidence)->exists(conformsTo(TestRun))) or downstream(producesEvidence)->exists(conformsTo(TestRun) and (attributes.verdict == 'pass' or attributes.verdict == 'VerdictKind::pass'))";
        constraint { true }
    }

    constraint def SoftwareSegregationIsolationRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-MED-036"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::medicalDevice;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "SoftwareModule";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "A Class B or C software item implementing a risk control should be segregated in an IsolationBoundary or FaultContainmentRegion (IEC 62304 clause 5.3.5).";
        attribute predicateExpression = "not((attributes.safetyClass == 'B' or attributes.safetyClass == 'C') and upstream(controlImplementedBy)->notEmpty()) or downstream(allocatedTo)->exists(conformsTo(IsolationBoundary) or conformsTo(FaultContainmentRegion)) or upstream(contains)->exists(conformsTo(IsolationBoundary) or conformsTo(FaultContainmentRegion))";
        constraint { true }
    }
    #EnforcesClause dependency from SoftwareSegregationIsolationRule to iec62304::iec62304Clause5::iec62304Clause5_3::iec62304Clause5_3_5;

    constraint def SoftwareRiskControlTraceRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-MED-037"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::medicalDevice;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "SoftwareModule";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "A Class C software item should trace to risk analysis, either as a cause of a hazardous situation/hazard or as an implementation of a risk control (IEC 62304 clauses 7.1.1 and 7.1.2).";
        attribute predicateExpression = "not(attributes.safetyClass == 'C') or downstream(causes)->exists(conformsTo(HazardCause) or conformsTo(Hazard)) or upstream(controlImplementedBy)->notEmpty()";
        constraint { true }
    }
    #EnforcesClause dependency from SoftwareRiskControlTraceRule to iec62304::iec62304Clause7::iec62304Clause7_1::iec62304Clause7_1_1, iec62304::iec62304Clause7::iec62304Clause7_1::iec62304Clause7_1_2;

    // ─── Cybersecurity Layer Rules ───────────────────────────────────────

    constraint def ThreatMitigationRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-MED-040"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::medicalDevice;
        attribute obligation = RuleObligationKind::required;
        // To confirm: inferred from the section scope; confirm.
        attribute appliesTo = "Threat";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "FDA cybersecurity guidance requires every threat to derive a security requirement and have a mitigation.";
        attribute predicateExpression = "derivesCyberRequirement->size() >= 1 and upstream(mitigates)->size() >= 1";
        constraint { true }
    }
    #EnforcesClause dependency from ThreatMitigationRule to fdaCybersecurity::fdaCyberSection5::fdaCyberSection5A;

    constraint def AssetThreatLinkRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-MED-041"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::medicalDevice;
        attribute obligation = RuleObligationKind::required;
        // To confirm: inferred from the section scope; confirm.
        attribute appliesTo = "CybersecurityAsset";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "Assets should have threat analysis per FDA cybersecurity guidance.";
        attribute predicateExpression = "threatenedBy->size() >= 1";
        constraint { true }
    }
    #EnforcesClause dependency from AssetThreatLinkRule to fdaCybersecurity::fdaCyberSection5::fdaCyberSection5A;

    constraint def VulnerabilityAssessedRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-MED-042"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::medicalDevice;
        attribute obligation = RuleObligationKind::required;
        attribute appliesTo = "Vulnerability";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "A known vulnerability is assessed for the software and system it is in, so that its effect on the device is decided and not left open.";
        attribute predicateExpression = "upstream(assessesVulnerability)->notEmpty()";
        constraint { true }
    }
    #EnforcesClause dependency from VulnerabilityAssessedRule to fdaCybersecurity::fdaCyberSection6;

    constraint def VulnerabilityDecisionReasonRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-MED-043"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::medicalDevice;
        attribute obligation = RuleObligationKind::required;
        attribute appliesTo = "VulnerabilityAssessment";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "A decision can be reviewed only with its reason: why the device is not affected, what is done where it is, or the version that fixes it.";
        attribute predicateExpression = "attributes.exploitabilityStatus == 'underInvestigation' or (attributes.exploitabilityStatus == 'notAffected' and (attributes.notAffectedReason != '' or attributes.decisionStatement != '')) or (attributes.exploitabilityStatus == 'affected' and attributes.decisionStatement != '') or (attributes.exploitabilityStatus == 'fixed' and attributes.fixedInVersion != '')";
        constraint { true }
    }
    #EnforcesClause dependency from VulnerabilityDecisionReasonRule to fdaCybersecurity::fdaCyberSection5::fdaCyberSection5A;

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

    // Automatically detected UI bounds require reviewer confirmation.
    // This rule warns when detectionMethod is automatic and confirmedBy is empty.
    constraint def BoundsDetectionConfirmedRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-MED-112"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "UIElement";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "Automatically detected bounds are a proposal until a reviewer confirms them; released UI documentation should contain no unconfirmed automatic bounds.";
        attribute predicateExpression = "not(attributes.detectionMethod == 'automatic') or attributes.confirmedBy != ''";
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

    // ─── Risk analysis and software lifecycle rules (clause by clause) ─────
    // Written from the classification in plans/memo-rules-domain-trace-and-editor.md
    // (Step 5): each checks a property the model carries, and each traces to the clause it enforces.

    constraint def HazardHasSituationRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-MED-005"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::medicalDevice;
        attribute obligation = RuleObligationKind::required;
        attribute appliesTo = "Hazard";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "A hazard is analysed through the hazardous situations it can lead to: a hazard that reaches no hazardous situation has not been analysed far enough to estimate a risk.";
        attribute predicateExpression = "downstream(tracesRisk)->exists(conformsTo(HazardousSituation))";
        constraint { true }
    }
    #EnforcesClause dependency from HazardHasSituationRule to iso14971::iso14971Clause5::iso14971Clause5_4;

    constraint def SituationLeadsToHarmRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-MED-006"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::medicalDevice;
        attribute obligation = RuleObligationKind::required;
        attribute appliesTo = "HazardousSituation";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "A hazardous situation is described by the harm it can cause; one that reaches no harm leaves the severity of the risk unestimated.";
        attribute predicateExpression = "downstream(leadsToHarm)->exists(conformsTo(Harm))";
        constraint { true }
    }
    #EnforcesClause dependency from SituationLeadsToHarmRule to iso14971::iso14971Clause5::iso14971Clause5_4;

    constraint def RiskEstimateRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-MED-007"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::medicalDevice;
        attribute obligation = RuleObligationKind::required;
        attribute appliesTo = "Risk";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "A risk is estimated from the probability of occurrence and the severity of the harm; a risk missing either has no estimate.";
        attribute predicateExpression = "attributes.probabilityEstimate != '' and attributes.severityEstimate != ''";
        constraint { true }
    }
    #EnforcesClause dependency from RiskEstimateRule to iso14971::iso14971Clause5::iso14971Clause5_5;

    constraint def RiskAcceptabilityRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-MED-008"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::medicalDevice;
        attribute obligation = RuleObligationKind::required;
        attribute appliesTo = "Risk";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "Each estimated risk is evaluated against the acceptability criteria, so a risk states whether it is acceptable.";
        attribute predicateExpression = "attributes.acceptability != ''";
        constraint { true }
    }
    #EnforcesClause dependency from RiskAcceptabilityRule to iso14971::iso14971Clause6;

    constraint def ResidualRiskAcceptabilityRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-MED-009"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::medicalDevice;
        attribute obligation = RuleObligationKind::required;
        attribute appliesTo = "ResidualRisk";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "After risk control the residual risk is evaluated: it follows a control and states whether it is acceptable.";
        attribute predicateExpression = "reducedBy->size() >= 1 and attributes.acceptability != ''";
        constraint { true }
    }
    #EnforcesClause dependency from ResidualRiskAcceptabilityRule to iso14971::iso14971Clause7::iso14971Clause7_3;

    constraint def ResidualRiskEvaluatedRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-MED-014"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::medicalDevice;
        attribute obligation = RuleObligationKind::required;
        attribute appliesTo = "ResidualRisk";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "The overall residual risk is evaluated from the individual residual risks, so each residual risk is an input to that evaluation.";
        attribute predicateExpression = "evaluatedIn->size() >= 1";
        constraint { true }
    }
    #EnforcesClause dependency from ResidualRiskEvaluatedRule to iso14971::iso14971Clause8;

    // ISO 14971 clauses 5.2, 5.3 and 7.4 on the links the model already has: a misuse is not an item of the risk
    // chain, so it reaches the chain by `causes` (the risk can start at any element: an operational flow, an
    // FMEA row, a use error, a misuse); a safety-related characteristic reaches a hazard by `impactsSafety`; a
    // benefit is weighed against a risk by `weighedAgainst`.
    constraint def MisuseReachesSituationRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-MED-027"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::medicalDevice;
        attribute obligation = RuleObligationKind::required;
        attribute appliesTo = "ReasonablyForeseeableMisuse";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "Reasonably foreseeable misuse is an input to the risk analysis: a misuse that leads to no hazardous situation has not been analysed, and one that is not recorded as leading anywhere cannot be shown to have been considered.";
        attribute predicateExpression = "downstream(causes)->exists(conformsTo(HazardousSituation) or downstream(tracesRisk)->exists(conformsTo(HazardousSituation)))";
        constraint { true }
    }
    #EnforcesClause dependency from MisuseReachesSituationRule to iso14971::iso14971Clause5::iso14971Clause5_2;

    constraint def CharacteristicReachesHazardRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-MED-028"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::medicalDevice;
        attribute obligation = RuleObligationKind::required;
        attribute appliesTo = "SafetyRelatedCharacteristic";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "A characteristic that could affect safety is identified so that the hazards it bears on are analysed: one linked to no hazard has been identified and then left unused.";
        attribute predicateExpression = "downstream(impactsSafety)->exists(conformsTo(RiskItem))";
        constraint { true }
    }
    #EnforcesClause dependency from CharacteristicReachesHazardRule to iso14971::iso14971Clause5::iso14971Clause5_3;

    constraint def BenefitRiskWeighedRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-MED-029"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::medicalDevice;
        attribute obligation = RuleObligationKind::required;
        attribute appliesTo = "ResidualRisk";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "Where a residual risk calls for a benefit-risk analysis, the benefit it is weighed against is stated.";
        attribute predicateExpression = "attributes.benefitRiskRequired != 'true' or upstream(weighedAgainst)->exists(conformsTo(Benefit))";
        constraint { true }
    }
    #EnforcesClause dependency from BenefitRiskWeighedRule to iso14971::iso14971Clause7::iso14971Clause7_4;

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

    // Judged on a released or approved record only, as CR-ONT-088 is: a draft release is allowed to be unfinished.
    constraint def ReleaseContainsSoupRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-MED-114"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::medicalDevice;
        attribute obligation = RuleObligationKind::required;
        attribute appliesTo = "ReleaseRecord";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "A release of a system identifies every SOUP item its software depends on at a version, so it contains a version of each SOUP item that the system, anything it is composed of, or the software that realizes either, depends on. A version of a SOUP item is a version of each component nested in it.";
        attribute predicateExpression = "not(attributes.status == 'ElementStatusKind::approved' or attributes.status == 'ElementStatusKind::released') or downstream(releaseOf)->forAll(downstream(dependsOnSoup)->forAll((upstream(releaseOf)->exists(upstream(contains)->exists(id == subject.id)) or upstream(composes)->exists(upstream(releaseOf)->exists(upstream(contains)->exists(id == subject.id))))) and downstream(composes)->forAll(downstream(dependsOnSoup)->forAll((upstream(releaseOf)->exists(upstream(contains)->exists(id == subject.id)) or upstream(composes)->exists(upstream(releaseOf)->exists(upstream(contains)->exists(id == subject.id)))))) and downstream(realizedBy)->forAll(downstream(dependsOnSoup)->forAll((upstream(releaseOf)->exists(upstream(contains)->exists(id == subject.id)) or upstream(composes)->exists(upstream(releaseOf)->exists(upstream(contains)->exists(id == subject.id))))) and downstream(composes)->forAll(downstream(dependsOnSoup)->forAll((upstream(releaseOf)->exists(upstream(contains)->exists(id == subject.id)) or upstream(composes)->exists(upstream(releaseOf)->exists(upstream(contains)->exists(id == subject.id))))))) and downstream(composes)->forAll(downstream(realizedBy)->forAll(downstream(dependsOnSoup)->forAll((upstream(releaseOf)->exists(upstream(contains)->exists(id == subject.id)) or upstream(composes)->exists(upstream(releaseOf)->exists(upstream(contains)->exists(id == subject.id))))) and downstream(composes)->forAll(downstream(dependsOnSoup)->forAll((upstream(releaseOf)->exists(upstream(contains)->exists(id == subject.id)) or upstream(composes)->exists(upstream(releaseOf)->exists(upstream(contains)->exists(id == subject.id)))))))) and typedUsages->forAll(downstream(dependsOnSoup)->forAll((upstream(releaseOf)->exists(upstream(contains)->exists(id == subject.id)) or upstream(composes)->exists(upstream(releaseOf)->exists(upstream(contains)->exists(id == subject.id))))) and downstream(composes)->forAll(downstream(dependsOnSoup)->forAll((upstream(releaseOf)->exists(upstream(contains)->exists(id == subject.id)) or upstream(composes)->exists(upstream(releaseOf)->exists(upstream(contains)->exists(id == subject.id)))))) and downstream(realizedBy)->forAll(downstream(dependsOnSoup)->forAll((upstream(releaseOf)->exists(upstream(contains)->exists(id == subject.id)) or upstream(composes)->exists(upstream(releaseOf)->exists(upstream(contains)->exists(id == subject.id))))) and downstream(composes)->forAll(downstream(dependsOnSoup)->forAll((upstream(releaseOf)->exists(upstream(contains)->exists(id == subject.id)) or upstream(composes)->exists(upstream(releaseOf)->exists(upstream(contains)->exists(id == subject.id))))))) and downstream(composes)->forAll(downstream(realizedBy)->forAll(downstream(dependsOnSoup)->forAll((upstream(releaseOf)->exists(upstream(contains)->exists(id == subject.id)) or upstream(composes)->exists(upstream(releaseOf)->exists(upstream(contains)->exists(id == subject.id))))) and downstream(composes)->forAll(downstream(dependsOnSoup)->forAll((upstream(releaseOf)->exists(upstream(contains)->exists(id == subject.id)) or upstream(composes)->exists(upstream(releaseOf)->exists(upstream(contains)->exists(id == subject.id))))))))))";
        constraint { true }
    }
    #EnforcesClause dependency from ReleaseContainsSoupRule to iec62304::iec62304Clause8::iec62304Clause8_1::iec62304Clause8_1_2;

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

    // Judged on a released or approved record only, as CR-ONT-088 is.
    constraint def ReleaseContainsDocumentsRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-MED-116"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::medicalDevice;
        attribute obligation = RuleObligationKind::required;
        attribute appliesTo = "ReleaseRecord";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "The design history of a release holds the documents as they were approved for it, so a release contains a revision of every document in the design history of the item it is a release of.";
        attribute predicateExpression = "not(attributes.status == 'ElementStatusKind::approved' or attributes.status == 'ElementStatusKind::released') or downstream(releaseOf)->forAll(upstream(inDesignHistoryOf)->forAll(upstream(releaseOf)->exists(upstream(contains)->exists(id == subject.id))))";
        constraint { true }
    }
    #EnforcesClause dependency from ReleaseContainsDocumentsRule to iso13485::iso13485Clause7::iso13485Clause7_3::iso13485Clause7_3_10;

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

    constraint def ChangeImpactRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-MED-019"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::medicalDevice;
        attribute obligation = RuleObligationKind::required;
        attribute appliesTo = "ChangeRequest";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "A change request is analysed for its effect on the organisation, the released software and the systems that interface with it, and the analysis is recorded on the request.";
        attribute predicateExpression = "attributes.impactAssessment != ''";
        constraint { true }
    }
    #EnforcesClause dependency from ChangeImpactRule to iec62304::iec62304Clause6::iec62304Clause6_2::iec62304Clause6_2_3;

    constraint def ChangeApprovalRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-MED-025"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::medicalDevice;
        attribute obligation = RuleObligationKind::required;
        attribute appliesTo = "ChangeRequest";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "A change request records whether it was approved before the change is made.";
        attribute predicateExpression = "attributes.approvalStatus != ''";
        constraint { true }
    }
    #EnforcesClause dependency from ChangeApprovalRule to iec62304::iec62304Clause6::iec62304Clause6_2::iec62304Clause6_2_4, iec62304::iec62304Clause8::iec62304Clause8_2::iec62304Clause8_2_1;

    constraint def ChangeTraceRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-MED-026"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::medicalDevice;
        attribute obligation = RuleObligationKind::required;
        attribute appliesTo = "ChangeRequest";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "A change request is traceable to the items it changes, so it has a changes relation to at least one element.";
        attribute predicateExpression = "changes->size() >= 1";
        constraint { true }
    }
    #EnforcesClause dependency from ChangeTraceRule to iec62304::iec62304Clause8::iec62304Clause8_2::iec62304Clause8_2_4;
}
