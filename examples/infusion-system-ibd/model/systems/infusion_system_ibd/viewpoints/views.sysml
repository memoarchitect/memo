package memo_examples_infusion_system_ibd_views {
    private import memo_examples_infusion_system_ibd::*;
    private import memo_viewpoints_definitions::*;
    private import memo_core_enumerations::*;
    private import memo_core_elements::*;
    private import memo_viewpoints_logical_logical_viewpoint::*;

    view infusionSystemInterconnection : MemoInternalBlockView {
        ref :>> subjectElement = infusionSystem;
        @MemoIdentity { :>> label = "Infusion system interconnection"; :>> shortDescription = "Follow the connections between the pumping module, the delivery manifolds and the control electronics."; }
        ref :>> viewpointDefinition = logicalArchitectureViewpoint;
        expose memo_examples_infusion_system_ibd::*;
        attribute depth = 5;
    }
}
