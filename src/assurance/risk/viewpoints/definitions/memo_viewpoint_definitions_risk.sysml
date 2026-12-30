package memo_viewpoints_definitions_risk {
    private import ScalarValues::*;
    private import memo_core_elements::*;
    private import memo_core_dimensions::*;
    private import memo_core_terminology::*;
    private import memo_core_relationships::*;
    private import memo_viewpoints_stakeholders_concerns::*;
    private import memo_viewpoints_definitions_diagrams::*;

    view def MemoRiskView :> MemoGeneralView {
        @MemoIdentity { :>> label = "Risk view"; }
        attribute :>> permittedRelationshipKinds default = ("TracesRisk", "Mitigates", "Causes", "EstimatedFor", "ReducedBy", "EvaluatedIn", "AssessedAgainst", "WeighedAgainst", "ErrorAtElement", "ControlImplementedBy", "DerivesFrom", "VerifiedBy", "ProducesEvidence", "LeadsToHarm");
        attribute :>> permittedRelationshipLayers default = ("risk");
    }

    view def MemoFmeaView :> MemoGridView {
        @MemoIdentity { :>> label = "Fmea view"; }
    }
}
