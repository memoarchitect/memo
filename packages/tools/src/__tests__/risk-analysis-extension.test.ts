// ─── Refined ISO 14971 / SW dFMEA core risk module and opt-in risk_analysis extension ──
//
// Verifies with neutral test data (no product-specific terms) that:
// 1. Core Risk, RiskMatrix, RiskControlMeasure, ReducedBy, and FailureMode carry the
//    refined attributes (P1/P2, zones, AFAP, control effect on ReducedBy, SW failure
//    categories, fault condition, new-failure-mode assessment, applicable versions).
// 2. Projects opt in to `memo_extension_risk_analysis` via a single public import to
//    use essential performance, adverse events, clinical study hazards, and
//    control-introduced risk tracing.
// ─────────────────────────────────────────────────────────────────────────────

import { describe, expect, it } from 'vitest';
import { flaggedBy, rulesCompilers, validateWithFixture } from './helpers/rule-fixture.js';

const FIXTURE = `package fixture_risk_module {
    private import memo::*;
    public import memo_extension_risk_analysis::*;

    action fnMeasureRate : SystemFunction;

    part scoringSchemeA : RiskMatrix {
        attribute :>> scoringMethod = "sum";
        attribute :>> zoneActions = "Zone 1 broadly acceptable; Zone 2 team review; Zone 3 benefit-risk";
        attribute :>> effectiveDate = "2026-01-01";
    }

    part charMeasurement : SafetyRelatedCharacteristic {
        attribute :>> characteristic = "Measurement accuracy";
        attribute :>> safetyImpact = "Inaccurate display can lead to wrong dose";
        attribute :>> normalUseRelevant = true;
        attribute :>> faultConditionRelevant = true;
        attribute :>> applicable = true;
        attribute :>> response = "Value guides treatment decision";
        attribute :>> limits = "+/- 5%";
    }

    item fmStaleValue : FailureMode {
        attribute :>> softwareFailureCategory = SoftwareFailureCategoryKind::sequencingAndTiming;
        attribute :>> faultCondition = FaultConditionKind::singleFault;
        attribute :>> triggerContext = "normal";
        attribute :>> effect = "Old reading shown as live";
        attribute :>> assessedForNewFailureModes = true;
        attribute :>> securityRelated = false;
        attribute :>> applicableVersions = ("1.0", "1.1");
    }

    item hzWrongInfo : Hazard {
        attribute :>> subcategory = "incorrect measurement";
        attribute :>> energyOrAgent = "displayed data";
        attribute :>> foreseeable = true;
    }
    item hsWrongReliance : HazardousSituation {
        attribute :>> clinicalPhase = "during therapy";
    }
    item harmInappropriate : Harm {
        attribute :>> harmCategory = "Inappropriate treatment";
        attribute :>> interventionRequired = "medical intervention";
    }

    connection : TracesRisk connect hzWrongInfo to hsWrongReliance;
    connection : LeadsToHarm connect hsWrongReliance to harmInappropriate;

    part rskStale : Risk {
        attribute :>> p1Estimate = ProbabilityKind::occasional;
        attribute :>> p2Estimate = ProbabilityKind::occasional;
        attribute :>> riskZone = "2";
        attribute :>> residualRiskZone = "1";
        attribute :>> reducedAsFarAsPossible = true;
        attribute :>> benefitOutweighsRisk = true;
        attribute :>> discloseToUser = false;
        attribute :>> applicableVersions = ("1.0", "1.1");
    }
    connection : AssessedAgainst connect rskStale to scoringSchemeA;
    connection : EstimatedFor connect rskStale to hsWrongReliance;
    connection : EstimatedFor connect rskStale to harmInappropriate;

    part rcMarkStale : RiskControlMeasure {
        attribute :>> priorityRationale = "Timeout check is a protective measure";
        attribute :>> implementationStatus = "verified";
        attribute :>> effectivenessStatus = "verified";
        attribute :>> introducesNewRisk = false;
    }
    connection : ReducedBy connect rskStale to rcMarkStale {
        attribute :>> parameterChanged = RiskControlEffectKind::probability;
        attribute :>> reductionAmount = "-2";
        attribute :>> reductionRationale = "Stale value is flagged and cannot be mistaken for live data";
    }

    // Opt-in extension elements
    part epMeasure : RiskAnalysisEssentialPerformance {
        attribute :>> isEssentialPerformance = false;
        attribute :>> clinicalFunctionSummary = "Measure and display value";
        attribute :>> lossOrDegradationEffect = "Wrong or missing reading; backup method available";
        attribute :>> decisionRationale = "Residual risk remains acceptable with plausibility check";
        ref :>> evaluatedFunction = fnMeasureRate;
        ref :>> drivingRisk = rskStale;
    }

    part aeTreatment : RiskAnalysisAdverseEvent {
        attribute :>> bodySystemOrGroup = "Treatment effect";
        attribute :>> relatedness = RiskAnalysisRelatednessKind::device;
        attribute :>> clinicalSeverity = SeverityKind::serious;
        attribute :>> clinicalProbability = ProbabilityKind::remote;
        attribute :>> evidenceSource = "literature";
        attribute :>> listedInLabeling = true;
    }
    connection : RiskAnalysisMapsAdverseEvent connect aeTreatment to rskStale {
        attribute :>> severityMismatch = false;
        attribute :>> mappingRationale = "Observed severity matches estimated risk severity";
    }
    connection : RiskAnalysisCorrespondsToHarm connect aeTreatment to harmInappropriate;
}
`;

for (const { name, flags } of rulesCompilers) {
    describe(`Risk module and opt-in risk_analysis extension, through ${name}`, () => {
        it('compiles and validates core risk refinements and opt-in extension elements', () => {
            const report = validateWithFixture('fixture_risk_module', FIXTURE, flags);
            expect(flaggedBy(report, 'CR-MED-006')).toEqual([]);
        }, 240_000);
    });
}
