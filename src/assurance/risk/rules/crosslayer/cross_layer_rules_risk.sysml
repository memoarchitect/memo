package memo_rules_crosslayer_risk {
    private import ScalarValues::*;
    private import memo_core_consistency_rules::*;
    private import memo_core_enumerations_core::*;
    private import memo_core_elements::*;
    private import memo_artifacts_standards_traceability::EnforcesClause;
    private import memo_artifacts_standards_iec_62304::*;
    private import memo_artifacts_standards_iso_14971::*;

    constraint def RiskToReqTraceRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "XL-001"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::medicalDevice;
        attribute obligation = RuleObligationKind::required;
        // To confirm: inferred from the clause scopes; confirm.
        attribute appliesTo = "Hazard";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "Risk-requirement traceability required for regulatory submissions.";
        attribute predicateExpression = "derivesFrom->size() >= 1";
        constraint { true }
    }
    #EnforcesClause dependency from RiskToReqTraceRule to iso14971::iso14971Clause7::iso14971Clause7_2, iec62304::iec62304Clause5::iec62304Clause5_2::iec62304Clause5_2_3;
}
