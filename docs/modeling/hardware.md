# Model hardware

A controller board has one serial connector for a service tool. The board sends log records on one line and receives requests on another. In SysML, the connector is a **port**. Its transmit and receive lines are **nested ports**.

The example starts with this connector. It then adds the electronics inside the board, the service tool and a motor drive. [Download the motion unit model](../assets/modeling/motion-unit.sysml) to see all the declarations together.

<a id="1-say-what-crosses-the-connectors"></a>

## 1. Describe one connector

The board has a DB-9 connector. The name `service` identifies its role on the board. The type `SerialPort` describes the connector wherever the model uses it.

[![The controller board exposes one service port of type SerialPort.](../assets/modeling/hardware-one-port.svg){ .memo-presentation-graphic }](../assets/modeling/hardware-one-port.svg)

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

The service tool receives what the board transmits. Its port has the conjugate type `~SerialPort`. The tilde reverses the directions of the nested ports. The feature names stay the same.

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

[![SerialPort contains tx and rx ports. UsbCPort contains vbus and dataPair ports. EtherCatPort declares directed items.](../assets/modeling/hardware-ports.svg){ .memo-presentation-graphic }](../assets/modeling/hardware-ports.svg)

```sysml
--8<-- "docs/assets/modeling/motion-unit.sysml:usb"
```

The motor drive uses EtherCAT. Here the model describes the frames that cross the connector. It uses `out item` and `in item` because the design needs the two payloads. Use nested ports when you need to identify the individual lines or pin groups.

[![SerialLink and EtherCatLink both use digital electrical signaling. Each interface specifies its own electrical standard.](../assets/modeling/hardware-contracts.svg){ .memo-presentation-graphic }](../assets/modeling/hardware-contracts.svg)

```sysml
--8<-- "docs/assets/modeling/motion-unit.sysml:bus"
```

`EtherCatPort` specializes `EthernetPort`. A rule or view that selects Ethernet ports also finds the EtherCAT port.

<a id="4-build-the-parts-connect-the-ports-and-say-what-flows"></a>

## 6. Assemble the motion unit

The controller now has two connectors. The service tool receives the log. The motor drive receives commands and returns feedback. A `ConnectionBinding` identifies the cable that carries the fieldbus interface.

[![The controller sends commands to the drive and receives feedback on the same cable. A separate link carries the service log.](../assets/modeling/hardware-assembly.svg){ .memo-presentation-graphic }](../assets/modeling/hardware-assembly.svg)

```sysml
--8<-- "docs/assets/modeling/motion-unit.sysml:assembly"
```

The drive uses `~EtherCatPort`. The controller’s `outbound` item is an output, and the drive’s `outbound` item is an input. The feedback flow follows `inbound` in the opposite direction.

The cable has its own identity in the assembly. If two links share a harness, allocate both interfaces to that harness.

For another example, see [A nested port on an oximeter](../tutorials/hardware/03-a-nested-port.md).

## What validation asks next

Validation then asks for the rest of the design. Every hardware part sits in one tree whose root
realizes a system. Each part below the root realizes a logical component. Each part says whether it
touches the patient. [Implementation](../ontology/implementation.md) and
[Realization](../ontology/realization.md) explain those links. A processing node is placed by
deployment rather than in this tree: see [Model software](software.md).
