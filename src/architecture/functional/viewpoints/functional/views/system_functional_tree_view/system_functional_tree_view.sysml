package memo_viewpoints_functional_views_system_functional_tree_view {
    private import ScalarValues::*;

    private import memo_viewpoints_definitions_functional::*;
    private import memo_core_enumerations_core::*;
    private import memo_viewpoints_functional_functional_viewpoint::*;

    private import memo_core_elements::*;

    view systemFunctionalTreeView : MemoFunctionalTreeView {
        expose memo_viewpoints_functional_views_system_functional_tree_view::*;
        attribute depth = 2;
        @MemoIdentity { :>> providedId = "VIEW-FUNC-001"; :>> label = "SystemFunctionalTreeView"; }
        @MemoIdentity { :>> shortDescription = "Hierarchical decomposition of system functions."; }
        attribute :>> outputKind = (ViewOutputKind::diagram);
        attribute :>> presentationKind = (PresentationKind::blockDiagram);
        attribute :>> autoPopulate = true;
        attribute :>> queryDescription = "Include functions and their decomposition into subfunctions.";
        part :>> selectionQuery {
            @MemoIdentity { :>> providedId = "QRY-FUNC-001"; :>> label = "SystemFunctionalTreeQuery"; }
            attribute :>> includeElementKinds = ("SystemFunction", "ComponentFunction");
            attribute :>> includeLayers = ("functions");
            attribute :>> rationaleText = "Auto-populate the functional tree from the functions layer.";
        }
        ref :>> viewpointDefinition = functionalViewpoint;
    }
}
