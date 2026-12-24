package motion_unit {
    private import memo::*;

    // --8<-- [start:serial]
    item def SerialFrame specializes MemoItem;
    port def SerialLine specializes PhysicalPort { ref item payload : SerialFrame; }
    port def SerialPort specializes PhysicalPort {
        attribute :>> connectorType = "RS-232, DB-9";
        attribute :>> portKind = InterfaceKind::data;
        out port tx : SerialLine;
        in port rx : SerialLine;
    }
    // --8<-- [end:serial]

    // --8<-- [start:serial-link]
    interface def SerialLink specializes PhysicalInterface {
        attribute :>> signalingKind = SignalingKind::digital;
        attribute :>> mediumKind = PhysicalMediumKind::electrical;
        attribute :>> electricalStandard = "TIA-232-F";
    }
    // --8<-- [end:serial-link]

    // --8<-- [start:usb]
    port def UsbCPort specializes PhysicalPort {
        attribute :>> connectorType = "USB-C";
        attribute :>> portKind = InterfaceKind::data;
        out port vbus : PhysicalPort;
        inout port dataPair : PhysicalPort;
    }
    // --8<-- [end:usb]

    // --8<-- [start:bus]
    item def EtherCatFrame specializes MemoItem;
    port def EthernetPort specializes PhysicalPort {
        attribute :>> connectorType = "RJ45";
        attribute :>> portKind = InterfaceKind::network;
    }
    // EtherCAT is Ethernet with its own frames: one goes out, one comes back.
    port def EtherCatPort specializes EthernetPort {
        out item outbound : EtherCatFrame;
        in item inbound : EtherCatFrame;
    }
    interface def EtherCatLink specializes PhysicalInterface {
        attribute :>> signalingKind = SignalingKind::digital;
        attribute :>> mediumKind = PhysicalMediumKind::electrical;
        attribute :>> electricalStandard = "100BASE-TX";
        attribute :>> connectorStandard = "IEC 61076-3-106";
    }
    // --8<-- [end:bus]

    // --8<-- [start:assembly]
    part def ControllerBoard specializes HardwareAssembly;
    part def DriveModule specializes HardwareComponent;

    part motionUnit : HardwareAssembly {
        // --8<-- [start:controller]
        part controller : ControllerBoard {
            // --8<-- [start:port]
            port service : SerialPort;
            // --8<-- [end:port]
            port fieldbus : EtherCatPort;
            part mcu : ElectronicComponent {
                port uart : SerialPort;
            }
            bind service = mcu.uart;
        }
        // --8<-- [end:controller]
        part drive : DriveModule {
            port fieldbus : ~EtherCatPort;
        }
        part serviceTool : HardwareComponent {
            port service : ~SerialPort;
        }
        part fieldbusCable : Cable;

        interface fieldbusLink : EtherCatLink connect controller.fieldbus to drive.fieldbus;
        flow driveCommands : PhysicalTransfer
            from controller.fieldbus.outbound to drive.fieldbus.outbound {
            attribute :>> quantity = "EtherCAT process data";
        }
        flow driveFeedback : PhysicalTransfer
            from drive.fieldbus.inbound to controller.fieldbus.inbound {
            attribute :>> quantity = "EtherCAT process data";
        }
        allocation : ConnectionBinding allocate fieldbusLink to fieldbusCable;

        // --8<-- [start:service]
        interface serviceLink : SerialLink connect controller.service to serviceTool.service;
        flow serviceLog : PhysicalTransfer from controller.service.tx.payload to serviceTool.service.tx.payload;
        // --8<-- [end:service]

    }
    // --8<-- [end:assembly]
}
