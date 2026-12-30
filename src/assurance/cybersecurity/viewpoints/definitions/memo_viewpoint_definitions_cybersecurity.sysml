package memo_viewpoints_definitions_cybersecurity {
    private import ScalarValues::*;
    private import memo_core_elements::*;
    private import memo_core_dimensions::*;
    private import memo_core_terminology::*;
    private import memo_core_relationships::*;
    private import memo_viewpoints_stakeholders_concerns::*;
    private import memo_viewpoints_definitions_diagrams::*;

    view def MemoThreatModelView :> MemoGeneralView {
        @MemoIdentity { :>> label = "Threat Model view"; }
        attribute :>> permittedRelationshipKinds default = ("ThreatenedBy", "Exploits", "RealizedByScenario", "CrossesTrustBoundary", "Mitigates", "DerivesCyberRequirement", "ExposesAsset", "ImpactsSafety", "VerifiedBy");
        attribute :>> permittedRelationshipLayers default = ("cybersecurity");
    }
}
