package memo_viewpoints_software_views_software_architecture_view {
    private import ScalarValues::*;

    private import memo_viewpoints_definitions_diagrams::*;
    private import memo_core_enumerations_core::*;
    private import memo_viewpoints_software_software_viewpoint::*;

    private import memo_core_elements::*;

    view softwareArchitectureView : MemoBlockDefinitionView {
        expose memo_viewpoints_software_views_software_architecture_view::*;
        attribute depth = 2;
        @MemoIdentity { :>> providedId = "VIEW-SW-001"; :>> label = "SoftwareArchitectureView"; }
        @MemoIdentity { :>> shortDescription = "Software systems, components, and SOUP with their decomposition."; }
        attribute :>> outputKind = (ViewOutputKind::diagram);
        attribute :>> presentationKind = (PresentationKind::blockDiagram);
        attribute :>> autoPopulate = true;
        attribute :>> queryDescription = "Include software systems, components, and SOUP components with their decomposition.";
        part :>> selectionQuery {
            @MemoIdentity { :>> providedId = "QRY-SW-001"; :>> label = "SoftwareArchitectureQuery"; }
            attribute :>> includeElementKinds = ("SoftwareSystem", "SoftwareModule");
            attribute :>> includeLayers = ("software_structure");
            attribute :>> rationaleText = "Auto-populate the software architecture view from the software structure layer.";
        }
        ref :>> viewpointDefinition = softwareViewpoint;
    }
}
