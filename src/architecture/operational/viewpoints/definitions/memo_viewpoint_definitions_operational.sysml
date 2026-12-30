package memo_viewpoints_definitions_operational {
    private import ScalarValues::*;
    private import memo_core_elements::*;
    private import memo_core_enumerations_core::*;
    private import memo_core_enumerations_diagrams::*;
    private import memo_core_dimensions::*;
    private import memo_core_terminology::*;
    private import memo_core_relationships::*;
    private import memo_viewpoints_stakeholders_concerns::*;
    private import memo_viewpoints_definitions_diagrams::*;

    view def MemoContextView :> MemoDiagramView {
        @MemoIdentity { :>> label = "Context view"; }
        attribute :>> diagramKind = MemoDiagramKind::'context';
        attribute :>> viewKind = DiagramViewKind::general;
        attribute :>> presentationKind = PresentationKind::contextDiagram;
        ref :>> subjectElement[1];
    }

    view def MemoOperationalFlowView :> MemoActivityView {
        @MemoIdentity { :>> label = "Operational Flow view"; }
    }

    view def MemoUseCaseView :> MemoGeneralView {
        @MemoIdentity { :>> label = "Use Case view"; }
        attribute :>> permittedRelationshipKinds default = ("ParticipatesIn", "HasSubject", "IncludesStep", "Specialization");
    }
}
