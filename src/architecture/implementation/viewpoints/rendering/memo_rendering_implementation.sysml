package memo_viewpoints_rendering_implementation {
    private import ScalarValues::*;
    private import memo_core_elements::*;
    private import memo_viewpoints_definitions_layout::MemoLayoutLineStyle;
    private import memo_viewpoints_rendering_diagrams::*;

    part layerSoftwareRendering : LayerRendering {
        @MemoIdentity { :>> providedId = "LAYER-SOFTWARE"; :>> label = "SoftwareLayerRendering"; }
        attribute :>> layerId = "software";
        attribute :>> layerLabel = "Software";
        attribute :>> layerColor = "#5E35B1";
    }

    part layerSoftwareExtensionRendering : LayerRendering {
        @MemoIdentity { :>> providedId = "LAYER-SOFTWARE-EXTENSION"; :>> label = "Software Extension (ROS)LayerRendering"; }
        attribute :>> layerId = "software-extension";
        attribute :>> layerLabel = "Software Extension (ROS)";
        attribute :>> layerColor = "#5E35B1";
    }

    part layerHardwareRendering : LayerRendering {
        @MemoIdentity { :>> providedId = "LAYER-HARDWARE"; :>> label = "HardwareLayerRendering"; }
        attribute :>> layerId = "hardware";
        attribute :>> layerLabel = "Hardware";
        attribute :>> layerColor = "#1E4068";
    }

    part layerImplementationRendering : LayerRendering {
        @MemoIdentity { :>> providedId = "LAYER-IMPLEMENTATION"; :>> label = "ImplementationLayerRendering"; }
        attribute :>> layerId = "implementation";
        attribute :>> layerLabel = "Implementation";
        attribute :>> layerColor = "#5E35B1";
    }
    part kindInterfaceItemRendering : KindRendering { :>> kindName = "InterfaceItem"; :>> kindColor = "#048578"; }
    part kindDataItemRendering : KindRendering { :>> kindName = "DataItem"; :>> kindColor = "#048578"; }
    // Software
    part kindSoftwareElementRendering : KindRendering { :>> kindName = "SoftwareElement"; :>> kindColor = "#5E35B1"; }
    part kindSoftwareProcessRendering : KindRendering { :>> kindName = "SoftwareProcess"; :>> kindColor = "#5E35B1"; }
    part kindSoftwareThreadRendering : KindRendering { :>> kindName = "SoftwareThread"; :>> kindColor = "#5E35B1"; }
    part kindSoftwareSubprogramRendering : KindRendering { :>> kindName = "SoftwareSubprogram"; :>> kindColor = "#5E35B1"; }
    part kindFirmwareComponentRendering : KindRendering { :>> kindName = "FirmwareComponent"; :>> kindColor = "#5E35B1"; }
    part kindAlgorithmRendering : KindRendering { :>> kindName = "Algorithm"; :>> kindColor = "#5E35B1"; }
    part kindDataModelRendering : KindRendering { :>> kindName = "DataModel"; :>> kindColor = "#5E35B1"; }
    part kindConfigurationArtifactRendering : KindRendering { :>> kindName = "ConfigurationArtifact"; :>> kindColor = "#5E35B1"; }
    part kindSBOMEntryRendering : KindRendering { :>> kindName = "SBOMEntry"; :>> kindColor = "#5E35B1"; }
    part kindSoftwareBillOfMaterialsRendering : KindRendering { :>> kindName = "SoftwareBillOfMaterials"; :>> kindColor = "#5E35B1"; }
    part kindCloudServiceRendering : KindRendering { :>> kindName = "CloudService"; :>> kindColor = "#7047C4"; }
    part kindCloudDataStoreRendering : KindRendering { :>> kindName = "CloudDataStore"; :>> kindColor = "#7047C4"; }
    part kindSOUPSoftwareModuleRendering : KindRendering { :>> kindName = "SOUPSoftwareModule"; :>> kindColor = "#512DA8"; }
    part kindAPICallRendering : KindRendering { :>> kindName = "APICall"; :>> kindColor = "#512DA8"; }
    part kindOTSSoftwareComponentRendering : KindRendering { :>> kindName = "OTSSoftwareComponent"; :>> kindColor = "#512DA8"; }
    // Hardware: assemblies, components, and what connects them
    part kindPhysicalElementRendering : KindRendering { :>> kindName = "PhysicalElement"; :>> kindColor = "#1E4068"; }
    part kindPhysicalComponentRendering : KindRendering { :>> kindName = "PhysicalComponent"; :>> kindColor = "#264F7D"; }
    part kindNetworkInterfaceRendering : KindRendering { :>> kindName = "NetworkInterface"; :>> kindColor = "#234A75"; }
    part kindPhysicalTransferRendering : KindRendering { :>> kindName = "PhysicalTransfer"; :>> kindColor = "#234A75"; }
    // User interface
    part kindUserInterfaceRendering : KindRendering { :>> kindName = "UserInterface"; :>> kindColor = "#6A42C2"; }
    part kindUIElementRendering : KindRendering { :>> kindName = "UIElement"; :>> kindColor = "#6A42C2"; }
    part kindUIActionRendering : KindRendering { :>> kindName = "UIAction"; :>> kindColor = "#6A42C2"; }
    part kindInteractionFlowRendering : KindRendering { :>> kindName = "InteractionFlow"; :>> kindColor = "#6A42C2"; }
}
