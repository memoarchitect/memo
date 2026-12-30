package memo_viewpoints_logical_views_logical_architecture_view {
    private import ScalarValues::*;

    private import memo_viewpoints_definitions_diagrams::*;
    private import memo_core_enumerations_core::*;
    private import memo_viewpoints_logical_logical_viewpoint::*;

    private import memo_core_elements::*;

    view logicalArchitectureView : MemoBlockDefinitionView {
        expose memo_viewpoints_logical_views_logical_architecture_view::*;
        attribute depth = 2;
        @MemoIdentity { :>> providedId = "VIEW-LOG-001"; :>> label = "LogicalArchitectureView"; }
        @MemoIdentity { :>> shortDescription = "Logical components and their interfaces."; }
        attribute :>> outputKind = (ViewOutputKind::diagram);
        attribute :>> presentationKind = (PresentationKind::blockDiagram);
        attribute :>> autoPopulate = true;
        attribute :>> queryDescription = "Include logical components and the interfaces that connect them.";
        part :>> selectionQuery {
            @MemoIdentity { :>> providedId = "QRY-LOG-001"; :>> label = "LogicalArchitectureQuery"; }
            attribute :>> includeElementKinds = ("LogicalComponent", "MemoInterface");
            attribute :>> includeLayers = ("logical_structure", "interfaces");
            attribute :>> rationaleText = "Auto-populate the logical architecture view from the logical structure and interfaces layers.";
        }
        ref :>> viewpointDefinition = logicalArchitectureViewpoint;
    }
}
