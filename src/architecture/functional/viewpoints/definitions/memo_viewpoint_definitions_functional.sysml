package memo_viewpoints_definitions_functional {
    private import ScalarValues::*;
    private import memo_core_elements::*;
    private import memo_core_dimensions::*;
    private import memo_core_terminology::*;
    private import memo_core_relationships::*;
    private import memo_viewpoints_stakeholders_concerns::*;
    private import memo_viewpoints_definitions_diagrams::*;

    view def MemoFunctionalTreeView :> MemoTreeView {
        @MemoIdentity { :>> label = "Functional Tree view"; }
        attribute :>> permittedRelationshipKinds default = ("Composes", "Specialization", "Subsets", "ElementTriggersAction", "Performs", "AllocatedTo");
    }

    view def MemoFunctionalFlowView :> MemoActivityView {
        @MemoIdentity { :>> label = "Functional Flow view"; }
    }

    view def MemoAllocationView :> MemoGridView {
        @MemoIdentity { :>> label = "Allocation view"; }
        attribute :>> permittedRelationshipKinds default = ("AllocatedTo");
    }
}
