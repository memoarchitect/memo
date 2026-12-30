package memo_rules_closure_risk {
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

    // The risk that remains is stated either as a ResidualRisk part or as the `residual…` estimates of the Risk itself.
    // These rules check both; a Risk without a residual estimate is not their subject.
    constraint def ResidualRiskAcceptabilityRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-MED-009"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::medicalDevice;
        attribute obligation = RuleObligationKind::required;
        attribute appliesTo = "Risk";
        attribute subjectCondition = "conformsTo(ResidualRisk) or attributes.residualProbabilityEstimate != '' or attributes.residualSeverityEstimate != '' or attributes.residualRiskZone != ''";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "After risk control the residual risk is evaluated: it follows a control and states whether it is acceptable.";
        attribute predicateExpression = "(conformsTo(ResidualRisk) and reducedBy->size() >= 1 and attributes.acceptability != '') or (not(conformsTo(ResidualRisk)) and (reducedBy->size() >= 1 or upstream(mitigates)->exists(conformsTo(RiskControlMeasure))) and attributes.residualRiskZone != '')";
        constraint { true }
    }
    #EnforcesClause dependency from ResidualRiskAcceptabilityRule to iso14971::iso14971Clause7::iso14971Clause7_3;

    constraint def ResidualRiskEvaluatedRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-MED-014"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::medicalDevice;
        attribute obligation = RuleObligationKind::required;
        attribute appliesTo = "Risk";
        attribute subjectCondition = "conformsTo(ResidualRisk) or attributes.residualProbabilityEstimate != '' or attributes.residualSeverityEstimate != '' or attributes.residualRiskZone != ''";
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
        attribute appliesTo = "Risk";
        attribute subjectCondition = "conformsTo(ResidualRisk) or attributes.residualProbabilityEstimate != '' or attributes.residualSeverityEstimate != '' or attributes.residualRiskZone != ''";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "Where a residual risk calls for a benefit-risk analysis, the benefit it is weighed against is stated.";
        attribute predicateExpression = "(attributes.benefitRiskRequired != 'true' and attributes.residualBenefitRiskRequired != 'true') or upstream(weighedAgainst)->exists(conformsTo(Benefit))";
        constraint { true }
    }
    #EnforcesClause dependency from BenefitRiskWeighedRule to iso14971::iso14971Clause7::iso14971Clause7_4;
}
