# Model hardware

A controller board has one serial connector for a service tool. The board sends log records on one line and receives requests on another. In SysML, the connector is a **port**. Its transmit and receive lines are **nested ports**.

The example starts with this connector. It then adds the electronics inside the board, the service tool and a motor drive. [Download the motion unit model](../assets/modeling/motion-unit.sysml) to see all the declarations together.

<a id="1-say-what-crosses-the-connectors"></a>

## 1. Describe one connector

The board has a DB-9 connector. The name `service` identifies its role on the board. The type `ServicePort` describes the connector wherever the model uses it.

[![The controller board exposes one service port of type ServicePort.](../assets/modeling/hardware-one-port.svg){ .memo-presentation-graphic }](../assets/modeling/hardware-one-port.svg)

```sysml
--8<-- "docs/assets/modeling/motion-unit.sysml:port"
```

This line belongs inside the controller. To see what the port carries, open its definition.

<a id="2-make-a-port-type-for-each-kind-of-connector"></a>

## 2. Show the nested ports

The connector has two lines. From the controller’s perspective, a frame leaves through `tx` and arrives through `rx`. Both lines use the same type, `SerialLine`. The direction belongs to each use of that type.

[![Inside service, the tx port sends SerialFrame items and the rx port receives them. Each line references its own payload.](../assets/modeling/hardware-nested.svg){ .memo-presentation-graphic }](../assets/modeling/hardware-nested.svg)

```sysml
--8<-- "docs/assets/modeling/motion-unit.sysml:serial"
```

Read `controller.service.tx.payload` from left to right.

| Name | What it identifies |
| --- | --- |
| `controller` | The board in the motion unit |
| `service` | The connector on that board |
| `tx` | The transmit line inside the connector |
| `payload` | The frame carried by the line |

The receive path ends in `service.rx.payload`. A second connector on the board would have its own pair of lines.

## 3. Connect the port to the electronics

The board contains a microcontroller, `mcu`. Its serial interface is a UART. The binding makes the board’s external port and the UART port refer to the same connection. Other parts can use `service` without depending on the internal name `mcu.uart`.

[![The service port at the controller boundary binds to the UART port on the enclosed microcontroller.](../assets/modeling/hardware-binding.svg){ .memo-presentation-graphic }](../assets/modeling/hardware-binding.svg)

```sysml
--8<-- "docs/assets/modeling/motion-unit.sysml:controller"
```

<a id="3-make-an-interface-type-for-each-kind-of-link"></a>

## 4. Connect the service tool

The service tool receives what the board transmits. Its port has the conjugate type `~ServicePort`. The tilde reverses the directions of the nested ports. The feature names stay the same.

[![The controller sends on tx. The conjugate service tool receives on tx. The rx line supports the opposite direction.](../assets/modeling/hardware-service.svg){ .memo-presentation-graphic }](../assets/modeling/hardware-service.svg)

```sysml
--8<-- "docs/assets/modeling/motion-unit.sysml:serial-link"
```

The interface joins the outer ports. The `serviceLog` flow specifies which nested line carries a log record.

```sysml
--8<-- "docs/assets/modeling/motion-unit.sysml:service"
```

Both ends of this flow use `tx.payload`. On the controller, `tx` is an output. On the tool, it is an input. The connector also supports the reverse direction. This model specifies only the log transfer.

## 5. Compare other connectors

A USB-C port can group a power output and a bidirectional data pair. Each nested port has its own direction, just as the serial lines do.

[![ServicePort contains tx and rx ports. UsbCPort contains vbus and dataPair ports. DriveBusPort declares directed items.](../assets/modeling/hardware-ports.svg){ .memo-presentation-graphic }](../assets/modeling/hardware-ports.svg)

```sysml
--8<-- "docs/assets/modeling/motion-unit.sysml:usb"
```

The motor drive uses EtherCAT. Here the model describes the frames that cross the connector. It uses `out item` and `in item` because the design needs the two payloads. Use nested ports when you need to identify the individual lines or pin groups.

[![SerialLink and EtherCatLink both use digital electrical signaling. Each interface specifies its own electrical standard.](../assets/modeling/hardware-contracts.svg){ .memo-presentation-graphic }](../assets/modeling/hardware-contracts.svg)

```sysml
--8<-- "docs/assets/modeling/motion-unit.sysml:bus"
```

`DriveBusPort` specializes MEMO's `EtherCatPort`, which specializes `EthernetPort`. A rule or view that selects Ethernet ports also finds the drive bus port.

### Choose a port type

The type of a port says which technology it uses. MEMO supplies these types. The first level says how the port signals.

| Level 1 | Types under it |
| --- | --- |
| `AnalogPort` | `VoltageSignalPort`, `CurrentLoopPort`, `AnalogAudioPort`, `VgaPort` |
| `DigitalPort` | `SerialPort`, `UsbPort`, `EthernetPort`, `VideoPort`, `WirelessPort` |
| `DiscretePort` | None |
| `PulsePort` | None |
| `PowerPort` | `MainsPowerPort`, `DcSupplyPort` |

| Digital family | Types under it |
| --- | --- |
| `SerialPort` | `UartPort`, `Rs232Port`, `Rs485Port`, `SpiPort`, `I2cPort`, `CanPort`, `CanFdPort` |
| `UsbPort` | `Usb2Port`, `Usb3Port` (`Usb3Gen1Port`, `Usb3Gen2Port`, `Usb3Gen2x2Port`), `Usb4Port` |
| `EthernetPort` | `Ethernet100BaseTxPort`, `Ethernet1000BaseTPort`, `Ethernet10GBaseTPort`, `EtherCatPort`, `ProfinetPort`, `EtherNetIpPort` |
| `VideoPort` | `HdmiPort`, `DisplayPortPort`, `DviPort`, `MipiDsiPort` |
| `WirelessPort` | `WifiPort`, `BluetoothPort`, `NfcPort` |

`SpiPort` and `I2cPort` each have a type for either end, such as `SpiControllerPort` and `SpiPeripheralPort`.

If a technology is missing, specialize the nearest type in your project. The type does not name the plug. USB-C is a `connectorType`, and `Usb3Port` is the technology that uses it.

### Count the ports

A question about a type includes the types under it. `DigitalPort` finds the serial, USB and Ethernet ports. Count ports and not links, because one link joins two ports and a spare port has no link.

A nested port is also a port. The `vbus` line of a USB-C port is a `DcSupplyPort`, so it counts as power. When an outer port is bound to a port inside the part, both are in the model. Count the outer one to count connectors.

### State the speed

| Where | What it says |
| --- | --- |
| `maximumBitRateBps` on a digital port | The most the port can carry |
| `bitRateBps` on the interface | What this link runs at |

These types already have a maximum:

| Type | Maximum |
| --- | --- |
| `CanPort` | 1 Mbit/s |
| `CanFdPort` | 5 Mbit/s |
| `EtherCatPort`, `Ethernet100BaseTxPort` | 100 Mbit/s |
| `Usb2Port` | 480 Mbit/s |
| `Ethernet1000BaseTPort` | 1 Gbit/s |
| `Usb3Gen1Port` | 5 Gbit/s |
| `Usb3Gen2Port`, `Ethernet10GBaseTPort` | 10 Gbit/s |
| `Usb3Gen2x2Port` | 20 Gbit/s |

For the others the technology allows several speeds, so state it on the port:

```sysml
port console : Rs485Port { attribute :>> maximumBitRateBps = 10 [mega*bit/s]; }
```

To state such a speed once, give it a type in your project and use that type on each port:

```sysml
port def FieldLinePort specializes Rs485Port { attribute :>> maximumBitRateBps = 10 [mega*bit/s]; }
```

Validation warns when a link is faster than either of its ports (`CR-ONT-144`), when it joins ports that signal in different ways (`CR-ONT-145`), and when its `signalingKind` disagrees with its ports (`CR-ONT-146`).

### Find the speed between two points

A message can cross several links. The slowest link sets the speed of the whole path. If a message goes over Ethernet, then a serial line, then Ethernet, the serial line is the limit.

A path goes through a device only when the model says that the device passes the message on. Say it with a flow between the two ports, or with a `bind` when both are the same signal. Write it once, on the definition:

```sysml
part def Gateway specializes HardwareAssembly {
    port lan : Ethernet1000BaseTPort { inout item report : Report; }
    port line : FieldLinePort { inout item report : Report; }
    flow lanToLine : PhysicalTransfer from lan.report to line.report;
    flow lineToLan : PhysicalTransfer from line.report to lan.report;
}
```

MEMO Architect finds these paths on its **Interfaces** page. For a link with no `bitRateBps`, it uses the lower of the two port maximums and shows it as an upper limit. If a link has neither, the speed of the path is unknown.

<a id="4-build-the-parts-connect-the-ports-and-say-what-flows"></a>

## 6. Assemble the motion unit

The controller now has two connectors. The service tool receives the log. The motor drive receives commands and returns feedback. A `ConnectionBinding` identifies the cable that carries the fieldbus interface.

[![The controller sends commands to the drive and receives feedback on the same cable. A separate link carries the service log.](../assets/modeling/hardware-assembly.svg){ .memo-presentation-graphic }](../assets/modeling/hardware-assembly.svg)

```sysml
--8<-- "docs/assets/modeling/motion-unit.sysml:assembly"
```

The drive uses `~DriveBusPort`. The controller’s `outbound` item is an output, and the drive’s `outbound` item is an input. The feedback flow follows `inbound` in the opposite direction.

The cable has its own identity in the assembly. If two links share a harness, allocate both interfaces to that harness.

For another example, see [A nested port on an oximeter](../tutorials/hardware/03-a-nested-port.md).

## What validation asks next

Validation then asks for the rest of the design. Every hardware part sits in one tree whose root
realizes a system. Each part below the root realizes a logical component. Each part says whether it
touches the patient. [Implementation](../ontology/implementation.md) and
[Realization](../ontology/realization.md) explain those links. A processing node is placed by
deployment rather than in this tree: see [Model software](software.md).
