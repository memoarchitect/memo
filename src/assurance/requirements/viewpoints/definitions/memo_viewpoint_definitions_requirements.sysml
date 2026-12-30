package memo_viewpoints_definitions_requirements {
    private import ScalarValues::*;
    private import memo_core_elements::*;
    private import memo_core_dimensions::*;
    private import memo_core_terminology::*;
    private import memo_core_relationships::*;
    private import memo_viewpoints_stakeholders_concerns::*;
    private import memo_viewpoints_definitions_diagrams::*;

    view def MemoRequirementsView :> MemoGeneralView {
        @MemoIdentity { :>> label = "Requirements view"; }
    }

    view def MemoRequirementsTraceView :> MemoGridView {
        @MemoIdentity { :>> label = "Requirements Trace view"; }
        attribute :>> permittedRelationshipKinds default = ("DerivesFrom", "SatisfiedBy", "VerifiedBy", "Validates", "TestedByUsability", "ProducesEvidence");
        attribute :>> permittedRelationshipLayers default = ("requirements", "verification", "human-factors");
    }
}
