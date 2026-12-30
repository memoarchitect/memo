// The modeling steps of the implementation layer: its rows on the method map, the work done there, and the steps with what
// completes each. A methodology uses them by importing this package.
package memo_modeling_steps_implementation {
    private import ScalarValues::*;
    private import memo_core_elements::*;
    private import memo_core_enumerations_core::*;
    private import memo_viewpoints_stakeholders_concerns::*;
    private import memo_modeling_steps::*;
    private import memo_modeling_steps_logical::*;
    private import memo_viewpoints_catalog_implementation::*;
    private import memo_viewpoints_software_software_viewpoint::*;

    // ── On the method map ────────────────────────────────────────────────────

    part layerImplementation : MethodLayer {
        attribute :>> workbench = "architecture";
        attribute :>> treeKinds = ("PhysicalElement", "SoftwareElement");
        attribute :>> elementKinds = ("PhysicalElement", "HardwareSystem", "HardwareSubsystem", "PhysicalAssembly", "PhysicalSubassembly", "HardwareAssembly", "PhysicalComponent", "HardwareComponent", "AcousticComponent", "ThermalComponent", "ElectricalComponent", "ElectronicComponent", "PowerSupply", "Battery", "Cable", "ConnectorPin", "PhysicalConnectorPart", "NetworkMedium", "NetworkInterface", "FluidicComponent", "PneumaticComponent", "MechanicalPart", "Enclosure", "ManufacturingFixture", "ManufacturingTooling", "OpticalComponent", "Sensor", "Actuator", "PhysicalPort", "AnalogPort", "VoltageSignalPort", "CurrentLoopPort", "AnalogAudioPort", "VgaPort", "DigitalPort", "SerialPort", "UartPort", "Rs232Port", "Rs485Port", "SpiPort", "SpiControllerPort", "SpiPeripheralPort", "I2cPort", "I2cControllerPort", "I2cTargetPort", "CanPort", "CanFdPort", "UsbPort", "Usb2Port", "Usb3Port", "Usb3Gen1Port", "Usb3Gen2Port", "Usb3Gen2x2Port", "Usb4Port", "EthernetPort", "Ethernet100BaseTxPort", "Ethernet1000BaseTPort", "Ethernet10GBaseTPort", "EtherCatPort", "ProfinetPort", "EtherNetIpPort", "VideoPort", "HdmiPort", "DisplayPortPort", "DviPort", "MipiDsiPort", "WirelessPort", "WifiPort", "BluetoothPort", "NfcPort", "DiscretePort", "PulsePort", "PowerPort", "MainsPowerPort", "DcSupplyPort", "PhysicalInterface", "PhysicalTransfer", "DataMapping", "SoftwareComponent", "SoftwareProcess", "SoftwareThread", "FirmwareComponent", "CloudService", "CloudDataStore", "OTSSoftwareComponent", "SoftwareElement", "SoftwareSystem", "SoftwareSubsystem", "SoftwareModule", "SoftwareSubprogram", "Algorithm", "DataModel", "ConfigurationArtifact", "DataItem", "SOUPSoftwareModule", "OTSSoftwareModule", "APICall", "SBOMEntry", "SoftwareBillOfMaterials", "SoftwareInterface", "InterfaceItem", "DataInterface", "SoftwarePort", "SoftwareDataPort", "SoftwareEventPort", "SoftwareEventDataPort", "ComponentExchange", "UserInterface", "UIElement", "OperatorInterfaceElement", "ScreenCapture", "UIAction", "InteractionFlow");
        @MemoIdentity { :>> providedId = "ROW-ARC-4"; :>> label = "Implementation"; }
        doc /* How it is built. */
        attribute :>> axis = MethodAxisKind::architecture;
        attribute :>> stages = (WorkflowStageKind::implementation);
        ref :>> layerViewpoints = (vpSoftwareComponents, vpHardwareArchitecture, vpUILayout, softwareViewpoint);
    }

    // ── Steps ────────────────────────────────────────────────────────────────

    action stepSysSoftware : ModelingStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-14"; :>> label = "Realize the components in software"; }
        attribute :>> stage = WorkflowStageKind::implementation;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = softwareArchitect;
        ref :>> guideViewpoint = vpSoftwareComponents;
        attribute :>> outputKinds = ("SoftwareSystem");
        attribute :>> objectiveDescription = "Declare the software and the components it is made of.";
        attribute :>> entryCriteria = "Nothing: start here if the software exists.";
        attribute :>> exitCriteria = "The software is declared.";
    }

    action stepSysHardware : ModelingStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-15"; :>> label = "Realize the components in hardware"; }
        attribute :>> stage = WorkflowStageKind::implementation;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = hardwareEngineer;
        ref :>> guideViewpoint = vpHardwareArchitecture;
        attribute :>> outputKinds = ("PhysicalAssembly");
        attribute :>> objectiveDescription = "Declare the hardware assemblies, from the catalog where they are supplied.";
        attribute :>> entryCriteria = "Nothing: start here if the hardware exists.";
        attribute :>> exitCriteria = "The hardware assemblies are declared.";
    }

    action stepSysUserInterface : ModelingStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-16"; :>> label = "Lay out the user interface"; }
        attribute :>> stage = WorkflowStageKind::implementation;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = usabilityEngineer;
        ref :>> guideViewpoint = vpUILayout;
        attribute :>> outputKinds = ("UserInterface");
        attribute :>> objectiveDescription = "Declare the user interface and lay out its screens.";
        attribute :>> entryCriteria = "Nothing: start here if the screens exist.";
        attribute :>> exitCriteria = "The user interface is declared.";
    }

    // Recommended order: which step feeds which. It never holds a step back.
    first stepSysLogical then stepSysSoftware;
    first stepSysLogical then stepSysHardware;
    first stepSysSoftware then stepSysUserInterface;
}
