// Electrical / electronic realization subgroup. Electrical power and signal
// parts, plus cabling and connectivity media, specialize the physical roots in
// memo_architecture_implementation_hardware_common.
package memo_architecture_implementation_hardware_electrical {
    private import AADL;
    private import memo_core_stdlib_quantities::*;
    private import ScalarValues::*;
    private import memo_core_elements::MemoIdentity;
    private import memo_architecture_implementation_hardware_common::*;

    // Electrical insulation / means of protection class (IEC 60601-1).
    enum def IsolationClassKind {
        enum none;
        enum functional;
        enum basic;
        enum supplementary;
        enum double;
        enum reinforced;
        enum mopp;
        enum moop;
    }

    // Functional cable / harness category.
    enum def CableCategoryKind {
        enum power;
        enum signal;
        enum data;
        enum coaxial;
        enum fiberOptic;
        enum hybrid;
        enum harness;
    }

    part def ElectricalComponent specializes PhysicalComponent {
        @MemoIdentity { :>> label = "Electrical component"; }
        attribute ratedVoltageV : ElectricPotentialDifferenceValue[0..1];
        attribute ratedCurrentA : ElectricCurrentValue[0..1];
        attribute isolationClass : IsolationClassKind[0..1];
    }
    part def ElectronicComponent specializes PhysicalComponent {
        @MemoIdentity { :>> label = "Electronic component"; }
        attribute componentFamily : String;
    }
    part def PowerSupply specializes ElectricalComponent {
        @MemoIdentity { :>> label = "Power supply"; }
        attribute inputRange : String;
        attribute outputRails : String;
    }
    part def Battery specializes ElectricalComponent {
        @MemoIdentity { :>> label = "Battery"; }
        attribute chemistry : String;
        attribute capacity : ElectricChargeValue[0..1];
        attribute rechargeable : Boolean;
    }
    part def Cable specializes PhysicalComponent {
        @MemoIdentity { :>> label = "Cable"; }
        attribute cableCategory : CableCategoryKind[0..1];
        attribute conductorCount : String;
        attribute shielding : String;
    }
    part def ConnectorPin specializes PhysicalComponent {
        @MemoIdentity { :>> label = "Connector pin"; }
        attribute pinNumber : String;
        attribute signalName : String;
        attribute pinRole : String[0..1];
    }
    part def PhysicalConnectorPart specializes PhysicalComponent {
        @MemoIdentity { :>> label = "Physical connector part"; }
        attribute connectorStandard : String;
        attribute matingCycles : String;
        part pins : ConnectorPin[0..*];
    }
    part def NetworkMedium specializes PhysicalComponent, AADL::Bus {
        @MemoIdentity { :>> label = "Network medium"; }
        attribute mediumKind : String;
        attribute bandwidthSummary : String;
    }
    // Physical network interface device (NIC, Ethernet/Wi-Fi/CAN controller),
    // specializing AADL::Device (SAE AS5506 §6.5) so compute nodes can model
    // their network hardware alongside CPU, GPU, and RAM.
    part def NetworkInterface specializes PhysicalComponent, AADL::Device {
        @MemoIdentity { :>> label = "Network interface"; }
        attribute interfaceKind : String;
        attribute protocol : String;
        attribute linkSpeedSummary : String;
    }
}
