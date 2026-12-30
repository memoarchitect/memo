package memo_rules_closure_verification {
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
}
