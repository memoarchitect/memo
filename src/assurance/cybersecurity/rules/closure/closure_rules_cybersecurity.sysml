package memo_rules_closure_cybersecurity {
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
}
