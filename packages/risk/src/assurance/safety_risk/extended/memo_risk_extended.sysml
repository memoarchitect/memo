// Product-agnostic extended risk analysis elements and relations:
// - Essential performance evaluation (IEC 60601-1 §4.3)
// - Clinical adverse event register and product risk mapping (ISO 14971 §5.5 & §10, ISO 14155)
// - Clinical study hazard analysis (ISO 14155:2026)
// - Post-market signal comparison (ISO 14971 §10, ISO/TR 20416)
// - Control-introduced risk tracing (ISO 14971 §7.5)
//
// All definitions carry the `RiskAnalysis` prefix (extension namespace rule) and
// all relations specialize `MemoRelationship`.
package memo_assurance_safety_risk_extended {
    private import Metaobjects::SemanticMetadata;
    private import ScalarValues::*;
    private import memo_core_common::*;
    private import memo_core_enumerations_core::*;
    private import memo_core_enumerations_risk::*;
    private import memo_core_relationships::*;
    private import memo_assurance_safety_risk::*;
    private import memo_assurance_safety_risk_postmarket_surveillance::*;

    enum def RiskAnalysisRelatednessKind {
        enum device;
        enum procedure;
        enum both;
        enum unknown;
    }

    enum def RiskAnalysisSignalSourceKind {
        enum clinicalStudy;
        enum literature;
        enum registry;
        enum complaint;
        enum fieldService;
        enum consensusDocument;
    }

    // Essential performance determination (IEC 60601-1 §4.3): evaluates whether
    // loss or degradation of a clinical function results in unacceptable risk.
    part def RiskAnalysisEssentialPerformance specializes MemoPart {
        @MemoIdentity { :>> label = "Essential performance assessment"; }
        attribute isEssentialPerformance : Boolean;
        attribute clinicalFunctionSummary : String;
        attribute lossOrDegradationEffect : String;
        attribute decisionRationale : String;
        ref evaluatedFunction : MemoAction[0..*];
        ref drivingRisk : Risk[0..*];
    }

    // Clinical adverse event register entry (ISO 14971 §5.5 & §10, ISO 14155).
    part def RiskAnalysisAdverseEvent specializes MemoPart {
        @MemoIdentity { :>> label = "Adverse event"; }
        attribute bodySystemOrGroup : String;
        attribute relatedness : RiskAnalysisRelatednessKind;
        attribute clinicalSeverity : SeverityKind;
        attribute clinicalProbability : ProbabilityKind;
        attribute observedRate : String[0..1];
        attribute evidenceSource : String;
        attribute listedInLabeling : Boolean;
    }

    // Clinical investigation hazard record (ISO 14155:2026).
    part def RiskAnalysisClinicalStudyHazard specializes MemoPart {
        @MemoIdentity { :>> label = "Clinical study hazard"; }
        attribute studyPhase : String;
        attribute investigationalConfiguration : String;
        attribute commercialDelta : String;
        attribute studyControl : String;
        attribute participantInformation : String[0..1];
        ref evaluatedRisk : Risk[0..*];
    }

    // Post-market feedback signal compared against pre-market estimates (ISO 14971 §10, ISO/TR 20416).
    part def RiskAnalysisPostMarketSignal specializes PostMarketSurveillance {
        @MemoIdentity { :>> label = "Post-market signal"; }
        attribute signalSource : RiskAnalysisSignalSourceKind;
        attribute estimatedRating : String[0..1];
        attribute observedRating : String[0..1];
        attribute severityMismatch : Boolean[0..1];
    }

    // Maps an observed or expected clinical adverse event to a product Risk (ISO 14971 §10).
    connection def RiskAnalysisMapsAdverseEvent :> MemoRelationship {
        @MemoIdentity { :>> label = "Maps adverse event"; }
        attribute :>> isTrace = true;
        attribute severityMismatch : Boolean[0..1];
        attribute mappingRationale : String[0..1];
        end adverseEvent : RiskAnalysisAdverseEvent :>> source;
        end productRisk : Risk :>> target;
    }
    abstract connection riskAnalysisMapsAdverseEventLinks : RiskAnalysisMapsAdverseEvent[*];
    metadata def <riskAnalysisMapsAdverseEvent> RiskAnalysisMapsAdverseEventMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::ConnectionDefinition;
        :> annotatedElement : SysML::ConnectionUsage;
        :>> baseType = riskAnalysisMapsAdverseEventLinks meta SysML::Usage;
    }

    // Links a clinical adverse event to the Harm entry in the shared risk library.
    connection def RiskAnalysisCorrespondsToHarm :> MemoRelationship {
        @MemoIdentity { :>> label = "Corresponds to harm"; }
        attribute :>> isTrace = true;
        end adverseEvent : RiskAnalysisAdverseEvent :>> source;
        end harm : Harm :>> target;
    }
    abstract connection riskAnalysisCorrespondsToHarmLinks : RiskAnalysisCorrespondsToHarm[*];
    metadata def <riskAnalysisCorrespondsToHarm> RiskAnalysisCorrespondsToHarmMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::ConnectionDefinition;
        :> annotatedElement : SysML::ConnectionUsage;
        :>> baseType = riskAnalysisCorrespondsToHarmLinks meta SysML::Usage;
    }

    // Records a new risk introduced by a risk control measure (ISO 14971 §7.5).
    connection def RiskAnalysisIntroducesRisk :> MemoRelationship {
        @MemoIdentity { :>> label = "Introduces risk"; }
        attribute :>> isTrace = true;
        attribute assessmentRationale : String[0..1];
        end control : RiskControlMeasure :>> source;
        end introducedRisk : Risk :>> target;
    }
    abstract connection riskAnalysisIntroducesRiskLinks : RiskAnalysisIntroducesRisk[*];
    metadata def <riskAnalysisIntroducesRisk> RiskAnalysisIntroducesRiskMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::ConnectionDefinition;
        :> annotatedElement : SysML::ConnectionUsage;
        :>> baseType = riskAnalysisIntroducesRiskLinks meta SysML::Usage;
    }
}
