package memo_viewpoints_functional_views_function_allocation_view {
    private import ScalarValues::*;

    private import memo_viewpoints_definitions_functional::*;
    private import memo_core_enumerations_core::*;
    private import memo_viewpoints_functional_functional_viewpoint::*;

    private import memo_core_elements::*;

    view functionAllocationView : MemoAllocationView {
        expose memo_viewpoints_functional_views_function_allocation_view::*;
        attribute depth = 2;
        @MemoIdentity { :>> providedId = "VIEW-FUNC-002"; :>> label = "FunctionAllocationView"; }
        @MemoIdentity { :>> shortDescription = "Functions allocated to logical components."; }
        attribute :>> outputKind = (ViewOutputKind::diagram);
        attribute :>> presentationKind = (PresentationKind::traceMatrix);
        attribute :>> autoPopulate = true;
        attribute :>> queryDescription = "Include functions and the logical components they are allocated to.";
        part :>> selectionQuery {
            @MemoIdentity { :>> providedId = "QRY-FUNC-002"; :>> label = "FunctionAllocationQuery"; }
            attribute :>> includeElementKinds = ("SystemFunction", "ComponentFunction", "LogicalComponent");
            attribute :>> includeLayers = ("functions", "logical_structure");
            attribute :>> rationaleText = "Auto-populate function-to-component allocation from the functions and logical structure layers.";
        }
        ref :>> viewpointDefinition = functionalViewpoint;
    }
}
