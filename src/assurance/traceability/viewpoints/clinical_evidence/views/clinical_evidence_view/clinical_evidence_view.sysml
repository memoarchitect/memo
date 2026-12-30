package memo_viewpoints_clinical_views_clinical_evidence_view {
    private import ScalarValues::*;
    private import memo_core_elements::MemoIdentity;

    private import memo_viewpoints_definitions_diagrams::*;
    private import memo_core_enumerations_core::*;
    private import memo_core_enumerations_diagrams::*;

    view def MemoClinicalEvidenceView :> MemoDocumentView {
        @MemoIdentity { :>> label = "Clinical evidence view"; }
        attribute :>> viewKind = DocumentViewKind::clinical;
        attribute :>> generationRule = "Include use contexts, actors, and clinical evidence supporting the device's intended use, filtered to clinical concern.";
        attribute :>> outputKind = (ViewOutputKind::documentSection);
        attribute :>> presentationKind = (PresentationKind::narrativeSection);
    }
}
