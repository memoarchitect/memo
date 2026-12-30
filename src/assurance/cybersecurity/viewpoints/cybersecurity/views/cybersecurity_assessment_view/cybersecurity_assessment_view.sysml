package memo_viewpoints_cybersecurity_views_cybersecurity_assessment_view {
    private import ScalarValues::*;
    private import memo_core_elements::MemoIdentity;

    private import memo_viewpoints_definitions_diagrams::*;
    private import memo_core_enumerations_core::*;
    private import memo_core_enumerations_diagrams::*;

    view def MemoCybersecurityAssessmentView :> MemoDocumentView {
        @MemoIdentity { :>> label = "Cybersecurity assessment view"; }
        attribute :>> viewKind = DocumentViewKind::cybersecurityAssessment;
        attribute :>> generationRule = "Include cyber risks, exploitability, mitigations, security requirements, verification, residual risk, and postmarket evidence references.";
        attribute :>> outputKind = (ViewOutputKind::documentSection);
        attribute :>> presentationKind = (PresentationKind::riskTable);
    }
}
