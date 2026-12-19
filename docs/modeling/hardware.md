# Model hardware

Hardware is parts with ports. A port is a connector, and a port can own ports: a connector holds
groups of pins, each with its own direction. Two ports are joined by an interface, which is the
contract of the link. What crosses the link is a flow of an item. The cable or harness that carries
the link is a part of its own.

This page shows each of those steps on one example: a motion unit whose controller board drives a
motor drive over EtherCAT and talks to a service tool over a serial line. To learn the notation one
line at a time, follow [Model hardware, step by step](../tutorials/hardware/index.md). The
[Implementation layer](../ontology/implementation.md) lists every hardware definition.

## 1. Say what crosses the connectors

An item definition names what a link carries. Here it is a frame on the serial line and a frame on
the fieldbus.

```sysml
item def SerialFrame specializes MemoItem;
item def EtherCatFrame specializes MemoItem;
```

## 2. Make a port type for each kind of connector

`PhysicalPort` is the base. Specialize it once for each connector the product uses (USB, serial,
Ethernet, EtherCAT, a power inlet) and set what does not change from one use to the next:
`connectorType`, and `portKind` (data, power, network and so on).

A port that owns ports describes a connector with pin groups. The serial port holds a transmit line
and a receive line, each with a direction:

```sysml
port def SerialLine specializes PhysicalPort { ref item payload : SerialFrame; }
port def SerialPort specializes PhysicalPort {
    attribute :>> connectorType = "RS-232, DB-9";
    attribute :>> portKind = InterfaceKind::data;
    out port tx : SerialLine;
    in port rx : SerialLine;
}
port def UsbCPort specializes PhysicalPort {
    attribute :>> connectorType = "USB-C";
    attribute :>> portKind = InterfaceKind::data;
    out port vbus : PhysicalPort;
    inout port dataPair : PhysicalPort;
}
port def EthernetPort specializes PhysicalPort {
    attribute :>> connectorType = "RJ45";
    attribute :>> portKind = InterfaceKind::network;
}
// EtherCAT is Ethernet with its own frames: one goes out, one comes back.
port def EtherCatPort specializes EthernetPort {
    out item outbound : EtherCatFrame;
    in item inbound : EtherCatFrame;
}
```

A specialization can specialize another: `EtherCatPort` is an `EthernetPort`, so a rule or a view
that asks for Ethernet ports finds it.

!!! note "Names that are keywords"
    `frame`, `state`, `message` and `status` are reserved or already taken. Name a feature
    `payload`, `outbound` or `robotState` instead.

## 3. Make an interface type for each kind of link

`PhysicalInterface` is the contract between two ports. Specialize it per link and set how the link
signals: `signalingKind`, `mediumKind`, `electricalStandard`, `connectorStandard`, and the bit rate,
voltage or current where they apply.

```sysml
interface def SerialLink specializes PhysicalInterface {
    attribute :>> signalingKind = SignalingKind::digital;
    attribute :>> mediumKind = PhysicalMediumKind::electrical;
    attribute :>> electricalStandard = "TIA-232-F";
}
interface def EtherCatLink specializes PhysicalInterface {
    attribute :>> signalingKind = SignalingKind::digital;
    attribute :>> mediumKind = PhysicalMediumKind::electrical;
    attribute :>> electricalStandard = "100BASE-TX";
    attribute :>> connectorStandard = "IEC 61076-3-106";
}
```

## 4. Build the parts, connect the ports, and say what flows

```sysml
part def ControllerBoard specializes HardwareAssembly;
part def DriveModule specializes HardwareComponent;

part motionUnit : HardwareAssembly {
    part controller : ControllerBoard {
        port service : SerialPort;
        port fieldbus : EtherCatPort;
        part mcu : ElectronicComponent {
            port uart : SerialPort;
        }
        bind service = mcu.uart;
    }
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

    interface serviceLink : SerialLink connect controller.service to serviceTool.service;
    flow serviceLog : PhysicalTransfer from controller.service.tx.payload to serviceTool.service.tx.payload;
}
```

What each piece says:

- **Nesting.** A part inside a part is a part of it. `mcu` is on the controller board.
- **Connections go through the parent.** Nothing outside the board connects to `mcu` directly. The
  board has its own `service` port, and `bind service = mcu.uart` says the two are the same
  connection. The link from the service tool ends at the board's port.
- **The matching socket is the conjugate.** `~EtherCatPort` is the same port with every direction
  reversed, so the drive's `outbound` is an input. You declare a connector once and use its
  conjugate on the other side, with no mirror-image definition.
- **The interface joins two ports.** `fieldbusLink` is the contract for this one link, and it takes
  the signalling values from `EtherCatLink`.
- **A flow says what travels.** A flow runs from an `out` end to an `in` end, so it can start and end
  at a nested port's item (`controller.service.tx.payload`). A connector that carries traffic both
  ways has one flow for each direction.
- **The cable is a part.** `ConnectionBinding` allocates the interface to the cable that carries it.
  Two links on one harness are two allocations to the same cable.

## What validation asks next

Validation then asks for the rest of the design. Every hardware part sits in one tree whose root
realizes a system. Each part below the root realizes a logical component. Each part says whether it
touches the patient. [Implementation](../ontology/implementation.md) and
[Realization](../ontology/realization.md) explain those links. A processing node is placed by
deployment rather than in this tree: see [Model software](software.md).
