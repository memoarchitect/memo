# Lesson 6 · What flows

[Series overview](index.md) · Previous: [Connect them](05-connect-them.md) · Next: [Recap: the hardware](07-recap-hardware.md)

## The idea

The interface says the two units are connected. A **flow** says what moves
across it, and which way. Two things cross the probe interface: a drive current
out to the LEDs, and the photodiode's current back.

A flow goes from an `out` port to an `in` port. That is why the socket's pins got
directions in lesson 3: the flow can only be written once they have them.

![Two flows cross the probe interface in opposite directions](../../assets/tutorials/hardware/06-hardware.svg)

## Write it

After `interface probeLink`:

```sysml
    flow ledDriveCurrent : PhysicalTransfer
        from oximeter.probeSocket.ledDrive to fingerProbe.probePlug.ledDrive {
        doc /* The current that drives the LEDs. */
        attribute :>> nominalValue = 50 [milli*A];
    }
    flow photoCurrent : PhysicalTransfer
        from fingerProbe.probePlug.photoSignal to oximeter.probeSocket.photoSignal {
        doc /* The photodiode's current, in microamperes. */
    }
```

## Line by line


```sysml
flow ledDriveCurrent : PhysicalTransfer
```

- **Notation.** `flow` declares a flow usage, named `ledDriveCurrent`, typed by `PhysicalTransfer`.
- **What it says.** Something called `ledDriveCurrent` moves…
- **Why.** A flow, not a bind, because something does travel: a current from one unit to the other. `PhysicalTransfer` is MEMO's concrete flow type for hardware: its parent `PhysicalFlow` is abstract and declares no ends, and `PhysicalTransfer` adds them.

```sysml
from oximeter.probeSocket.ledDrive to fingerProbe.probePlug.ledDrive {
```

- **Notation.** `from a to b`: the source, then the target.
- **What it says.** …from the socket's LED pins to the plug's LED pins.
- A flow needs an `out` source and an `in` target.
  Lesson 3 therefore gave each pin a direction. The flow ends at the plug, not at the LEDs inside the probe: the bind from lesson 5 carries it on.

```sysml
doc /* The current that drives the LEDs. */
```

- **Notation.** `doc` holds the description of the element it is in.
- **What it says.** What moves is the LED drive current.
- **Why.** A reviewer can read what crosses the interface without opening a schematic.

```sysml
attribute :>> nominalValue = 50 [milli*A];
```

- **Notation.** A number with its unit in brackets. `milli*A` is the milliampere.
- **What it says.** Nominally 50 mA.
- **Why.** `PhysicalFlow` declares `nominalValue` as a quantity, so the value and its unit stay together.

```sysml
}
```

- **Notation.** Closes the flow.

```sysml
flow photoCurrent : PhysicalTransfer
    from fingerProbe.probePlug.photoSignal to oximeter.probeSocket.photoSignal {
```

- **Notation.** As above.
- **What it says.** The photodiode current moves the other way, from the plug back to the socket.
- **Why.** `from` and `to` swap because the direction swaps: the plug's `photoSignal` is the `out` end here.

```sysml
doc /* The photodiode's current, in microamperes. */
}
```

- **Notation.** As above; `}` closes the flow.
- **What it says.** What moves is the photodiode's current, measured in microamperes.
- **Why.** The example leaves the nominal value unset because it is not specified. A project must supply values required by its selected rules and analyses.

## Good to know

`flow` and `bind` are easy to confuse. Ask whether anything travels:

| | `flow` | `bind` |
|---|---|---|
| Something moves | yes | no |
| Directions | `out` to `in` | `in` to `in`, `out` to `out` |
| Typical place | between two parts | between a boundary port and a part inside |

For functions and logical components the same idea uses a different
`flow def`: `FunctionalTransfer` between functions, `LogicalTransfer` between
logical components.

## The model so far

```sysml
package pulse_oximeter {
    private import memo::*;

    part oximeter : HardwareAssembly {
        @MemoIdentity {
            :>> providedId = "HW-1";
            :>> label = "Pulse oximeter";
        }
        doc /* The handheld unit: case, battery, display and electronics. */

        in port chargeIn : PhysicalPort {
            @MemoIdentity { :>> label = "Charging socket"; }
            attribute :>> connectorType = "USB-C";
        }

        inout port probeSocket : PhysicalPort {
            @MemoIdentity { :>> label = "Probe socket"; }
            attribute :>> connectorType = "DB-9";

            out port ledDrive : PhysicalPort {
                @MemoIdentity { :>> label = "LED drive pins"; }
            }
            in port photoSignal : PhysicalPort {
                @MemoIdentity { :>> label = "Photodiode signal pins"; }
            }
        }

        part frontEnd : ElectronicComponent {
            @MemoIdentity { :>> providedId = "HW-2"; :>> label = "Analog front end"; }
            attribute :>> patientContact = false;
            out port ledDriveOut : PhysicalPort;
            in port signalIn : PhysicalPort;
        }

        bind probeSocket.ledDrive = frontEnd.ledDriveOut;
        bind probeSocket.photoSignal = frontEnd.signalIn;
    }

    part fingerProbe : HardwareAssembly {
        @MemoIdentity { :>> providedId = "HW-3"; :>> label = "Finger probe"; }

        inout port probePlug : PhysicalPort {
            attribute :>> connectorType = "DB-9";
            in port ledDrive : PhysicalPort;
            out port photoSignal : PhysicalPort;
        }

        part ledPair : ElectronicComponent {
            @MemoIdentity { :>> providedId = "HW-4"; :>> label = "Red and infrared LEDs"; }
            attribute :>> patientContact = false;
            in port driveIn : PhysicalPort;
        }
        part photodiode : Sensor {
            @MemoIdentity { :>> providedId = "HW-5"; :>> label = "Photodiode"; }
            attribute :>> measurand = "red and infrared light through the finger";
            attribute :>> patientContact = false;
            out port signalOut : PhysicalPort;
        }
        part fingerPad : MechanicalPart {
            @MemoIdentity { :>> providedId = "HW-6"; :>> label = "Finger pad"; }
            attribute :>> patientContact = true;
            attribute :>> contactNature = "intact skin, surface device";
            attribute :>> contactDuration = "limited, up to 24 h";
        }

        bind probePlug.ledDrive = ledPair.driveIn;
        bind probePlug.photoSignal = photodiode.signalOut;
    }

    interface probeLink : PhysicalInterface
        connect oximeter.probeSocket to fingerProbe.probePlug {
        @MemoIdentity { :>> providedId = "IF-1"; :>> label = "Probe interface"; }
        attribute :>> direction = DirectionKind::inputOutput;
    }

    flow ledDriveCurrent : PhysicalTransfer
        from oximeter.probeSocket.ledDrive to fingerProbe.probePlug.ledDrive {
        doc /* The current that drives the LEDs. */
        attribute :>> nominalValue = 50 [milli*A];
    }
    flow photoCurrent : PhysicalTransfer
        from fingerProbe.probePlug.photoSignal to oximeter.probeSocket.photoSignal {
        doc /* The photodiode's current, in microamperes. */
    }
}
```

Next: [Lesson 7 · Recap: the hardware](07-recap-hardware.md)
