package memo_rules_closure_assurance {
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
