package memo_viewpoints_usability_views_usability_engineering_view {
    private import ScalarValues::*;
    private import memo_core_elements::MemoIdentity;

    private import memo_viewpoints_definitions_diagrams::*;
    private import memo_core_enumerations_core::*;
    private import memo_core_enumerations_diagrams::*;

    view def MemoUsabilityEngineeringView :> MemoDocumentView {
        @MemoIdentity { :>> label = "Usability engineering view"; }
        attribute :>> viewKind = DocumentViewKind::usability;
        attribute :>> generationRule = "Include actors, use contexts, use errors, and requirements tagged with the usability concern to support the Usability Engineering Report.";
        attribute :>> outputKind = (ViewOutputKind::documentSection);
        attribute :>> presentationKind = (PresentationKind::narrativeSection);
    }
}
