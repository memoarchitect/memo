package memo_viewpoints_rendering_realization {
    private import ScalarValues::*;
    private import memo_core_elements::*;
    private import memo_viewpoints_definitions_layout::MemoLayoutLineStyle;
    private import memo_viewpoints_rendering_diagrams::*;

    part layerRealizationRendering : LayerRendering {
        @MemoIdentity { :>> providedId = "LAYER-REALIZATION"; :>> label = "RealizationLayerRendering"; }
        attribute :>> layerId = "realization";
        attribute :>> layerLabel = "Realization";
        attribute :>> layerColor = "#1E4068";
    }
    part kindProcessingNodeRendering : KindRendering { :>> kindName = "ProcessingNode"; :>> kindColor = "#173457"; }
    part kindMemoryDeviceRendering : KindRendering { :>> kindName = "MemoryDevice"; :>> kindColor = "#173457"; }
    // Deployment: software as it is put into service
    part kindSoftwareDeploymentUnitRendering : KindRendering { :>> kindName = "SoftwareDeploymentUnit"; :>> kindColor = "#512DA8"; }
    part kindContainerImageRendering : KindRendering { :>> kindName = "ContainerImage"; :>> kindColor = "#512DA8"; }
    part kindContainerRendering : KindRendering { :>> kindName = "Container"; :>> kindColor = "#512DA8"; }
    part kindContainerRuntimeRendering : KindRendering { :>> kindName = "ContainerRuntime"; :>> kindColor = "#512DA8"; }
    part kindRuntimeEnvironmentRendering : KindRendering { :>> kindName = "RuntimeEnvironment"; :>> kindColor = "#7047C4"; }
    part kindOperatingSystemRendering : KindRendering { :>> kindName = "OperatingSystem"; :>> kindColor = "#7047C4"; }
    part kindOperatingSystemKernelRendering : KindRendering { :>> kindName = "OperatingSystemKernel"; :>> kindColor = "#7047C4"; }
    part kindRTOSPartitionRendering : KindRendering { :>> kindName = "RTOSPartition"; :>> kindColor = "#7047C4"; }
    part kindHypervisorRendering : KindRendering { :>> kindName = "Hypervisor"; :>> kindColor = "#7047C4"; }
    part kindFlowSpecificationRendering : KindRendering { :>> kindName = "FlowSpecification"; :>> kindColor = "#5E35B1"; }
    part kindEndToEndFlowRendering : KindRendering { :>> kindName = "EndToEndFlow"; :>> kindColor = "#5E35B1"; }
}
