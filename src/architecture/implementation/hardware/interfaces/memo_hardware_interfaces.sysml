// Hardware boundary ports, physical interfaces, and physical flows. Moved from
// memo_architecture_realization_physical into Implementation (hardware) so port
// and interface contracts live alongside the hardware components that declare
// them; connector pinouts and physical harness bindings remain a Realization
// concern.
package memo_architecture_implementation_hardware_interfaces {
    private import AADL;
    private import memo_core_stdlib_quantities::*;
    private import ScalarValues::*;

    private import memo_core_common::*;
    private import memo_core_enumerations_core::*;
    private import memo_core_enumerations_implementation::*;

    // A physical boundary feature: the connector the outside world plugs into.
    //
    // A `port def`, not a part. Exchange ends are metaclass-neutral, and KerML
    // forbids a port from specializing a part-based type, so it specializes
    // `MemoPort` and `AADL::Feature` (so hardware device ports can participate
    // in AADL port connections alongside software ports).
    //
    // It declares no `direction`: the port usage carries `in` / `out` / `inout`
    // natively. `DirectionKind` is for the non-port constructs that need one —
    // see memo_core_enumerations.
    //
    // `portKind` is declared here AND on SoftwarePort rather than on a shared
    // base. `MemoPort` is the identification core and nothing else — the block
    // comment in memo_core_common makes that a stated invariant across all
    // bases — and pushing `portKind` down onto LogicalPort would give it a
    // second classifier beside `contentKind`. An intermediate `abstract port def`
    // holding one attribute is a class standing in for an attribute. One
    // attribute, two sites, no new type.
    port def PhysicalPort specializes MemoPort, AADL::Feature {
        @MemoIdentity { :>> label = "Physical port"; }
        attribute portKind : InterfaceKind;
        // AADL port category: a sampled sensor line and a queued interrupt line
        // fail differently under overload.
        attribute portCategory : PortCategoryKind;
        attribute connectorType : String;
    }

    // ─── Port types by technology ────────────────────────────────────────
    //
    // A port's TYPE says which technology it speaks, so "how many digital
    // ports has this system" is a question about types: a UsbPort is a
    // DigitalPort. The first level is the five values of SignalingKind.
    //
    //     PhysicalPort
    //     ├── AnalogPort    voltage, current loop, audio, VGA
    //     ├── DigitalPort   serial, USB, Ethernet, video, wireless
    //     ├── DiscretePort
    //     ├── PulsePort
    //     └── PowerPort     AC mains, DC supply
    //
    // The type is on the port and not on the link, because a port nothing is
    // plugged into is still a USB port. Three things are said elsewhere:
    //   - the plug (USB-C, RJ45, DB-9) in `connectorType`;
    //   - the rate, standard and protocol one link uses, on its
    //     PhysicalInterface;
    //   - the cable, as a part.
    //
    // A project adds a technology by specializing the nearest type here.

    port def AnalogPort specializes PhysicalPort {
        @MemoIdentity { :>> label = "Analog port"; }
        doc /* The quantity itself is the information. */
        attribute :>> portKind default InterfaceKind::analogSignal;
    }

    port def VoltageSignalPort specializes AnalogPort {
        @MemoIdentity { :>> label = "Voltage signal port"; }
        doc /* A signal carried as a voltage. */
    }

    port def CurrentLoopPort specializes AnalogPort {
        @MemoIdentity { :>> label = "Current loop port"; }
        doc /* A signal carried as a current, such as 4-20 mA. */
    }

    port def AnalogAudioPort specializes AnalogPort {
        @MemoIdentity { :>> label = "Analog audio port"; }
        doc /* A microphone, line or loudspeaker signal. */
    }

    port def VgaPort specializes AnalogPort {
        @MemoIdentity { :>> label = "VGA port"; }
        doc /* Analog video. It is under analog and not under video, which is digital. */
    }

    port def DigitalPort specializes PhysicalPort {
        @MemoIdentity { :>> label = "Digital port"; }
        doc /* The information is bits framed by a protocol. */
        attribute :>> portKind default InterfaceKind::digitalSignal;
        // The most this port can carry. A type sets it only where its standard
        // fixes one value; otherwise the port states it. What a link really
        // runs at is PhysicalInterface.bitRateBps.
        attribute maximumBitRateBps : BinaryDigitRateValue[0..1];
    }

    port def SerialPort specializes DigitalPort {
        @MemoIdentity { :>> label = "Serial port"; }
        doc /* A serial line or bus between devices or chips. */
    }

    port def UartPort specializes SerialPort {
        @MemoIdentity { :>> label = "UART port"; }
        doc /* Asynchronous serial at logic level. */
    }

    port def Rs232Port specializes SerialPort {
        @MemoIdentity { :>> label = "RS-232 port"; }
        doc /* Point-to-point serial, TIA-232. */
    }

    port def Rs485Port specializes SerialPort {
        @MemoIdentity { :>> label = "RS-485 port"; }
        doc /* Differential multi-drop serial, TIA-485. */
    }

    port def SpiPort specializes SerialPort {
        @MemoIdentity { :>> label = "SPI port"; }
        doc /* Serial Peripheral Interface, end not stated. */
    }

    port def SpiControllerPort specializes SpiPort {
        @MemoIdentity { :>> label = "SPI controller port"; }
        doc /* The end that drives the clock and selects the peripheral. */
    }

    port def SpiPeripheralPort specializes SpiPort {
        @MemoIdentity { :>> label = "SPI peripheral port"; }
        doc /* The end that is clocked and selected. */
    }

    port def I2cPort specializes SerialPort {
        @MemoIdentity { :>> label = "I2C port"; }
        doc /* Two-wire bus, end not stated. */
    }

    port def I2cControllerPort specializes I2cPort {
        @MemoIdentity { :>> label = "I2C controller port"; }
        doc /* The end that starts a transfer and drives the clock. */
    }

    port def I2cTargetPort specializes I2cPort {
        @MemoIdentity { :>> label = "I2C target port"; }
        doc /* The end that answers to an address. */
    }

    port def CanPort specializes SerialPort {
        @MemoIdentity { :>> label = "CAN port"; }
        doc /* Controller Area Network, ISO 11898. Classical CAN runs at up to 1 Mbit/s. */
        attribute :>> maximumBitRateBps default 1 [mega*bit/s];
    }

    port def CanFdPort specializes CanPort {
        @MemoIdentity { :>> label = "CAN FD port"; }
        doc /* CAN with a flexible data rate. ISO 11898-2 transceivers run at up to 5 Mbit/s; a faster one states its own. */
        attribute :>> maximumBitRateBps default 5 [mega*bit/s];
    }

    port def UsbPort specializes DigitalPort {
        @MemoIdentity { :>> label = "USB port"; }
        doc /* Universal Serial Bus, version not stated. */
    }

    port def Usb2Port specializes UsbPort {
        @MemoIdentity { :>> label = "USB 2 port"; }
        doc /* USB 2.0. High speed is 480 Mbit/s; a slower port states its own maximum. */
        attribute :>> maximumBitRateBps default 480 [mega*bit/s];
    }

    port def Usb3Port specializes UsbPort {
        @MemoIdentity { :>> label = "USB 3 port"; }
        doc /* USB 3.x, generation not stated. Ports run at up to 5, 10 or 20 Gbit/s. */
    }

    port def Usb3Gen1Port specializes Usb3Port {
        @MemoIdentity { :>> label = "USB 3.2 Gen 1 port"; }
        doc /* USB 3.2 Gen 1, also named USB 3.0 and USB 5Gbps. */
        attribute :>> maximumBitRateBps default 5 [giga*bit/s];
    }

    port def Usb3Gen2Port specializes Usb3Port {
        @MemoIdentity { :>> label = "USB 3.2 Gen 2 port"; }
        doc /* USB 3.2 Gen 2, also named USB 3.1 Gen 2 and USB 10Gbps. */
        attribute :>> maximumBitRateBps default 10 [giga*bit/s];
    }

    port def Usb3Gen2x2Port specializes Usb3Port {
        @MemoIdentity { :>> label = "USB 3.2 Gen 2x2 port"; }
        doc /* USB 3.2 Gen 2x2, two lanes, also named USB 20Gbps. */
        attribute :>> maximumBitRateBps default 20 [giga*bit/s];
    }

    port def Usb4Port specializes UsbPort {
        @MemoIdentity { :>> label = "USB4 port"; }
        doc /* USB4. Ports run at up to 20, 40 or 80 Gbit/s, so the port states which. */
    }

    port def EthernetPort specializes DigitalPort {
        @MemoIdentity { :>> label = "Ethernet port"; }
        doc /* IEEE 802.3, speed not stated. */
        attribute :>> portKind default InterfaceKind::network;
    }

    port def Ethernet100BaseTxPort specializes EthernetPort {
        @MemoIdentity { :>> label = "100BASE-TX port"; }
        doc /* Fast Ethernet over twisted pair, IEEE 802.3. */
        attribute :>> maximumBitRateBps default 100 [mega*bit/s];
    }

    port def Ethernet1000BaseTPort specializes EthernetPort {
        @MemoIdentity { :>> label = "1000BASE-T port"; }
        doc /* Gigabit Ethernet over twisted pair, IEEE 802.3. */
        attribute :>> maximumBitRateBps default 1 [giga*bit/s];
    }

    port def Ethernet10GBaseTPort specializes EthernetPort {
        @MemoIdentity { :>> label = "10GBASE-T port"; }
        doc /* 10 Gigabit Ethernet over twisted pair, IEEE 802.3. */
        attribute :>> maximumBitRateBps default 10 [giga*bit/s];
    }

    port def EtherCatPort specializes EthernetPort {
        @MemoIdentity { :>> label = "EtherCAT port"; }
        doc /* Fieldbus on 100 Mbit/s Ethernet, IEC 61158. */
        attribute :>> maximumBitRateBps default 100 [mega*bit/s];
    }

    port def ProfinetPort specializes EthernetPort {
        @MemoIdentity { :>> label = "PROFINET port"; }
        doc /* Industrial Ethernet, IEC 61158. */
    }

    port def EtherNetIpPort specializes EthernetPort {
        @MemoIdentity { :>> label = "EtherNet/IP port"; }
        doc /* Common Industrial Protocol over Ethernet, IEC 61158. */
    }

    port def VideoPort specializes DigitalPort {
        @MemoIdentity { :>> label = "Video port"; }
        doc /* A digital display link. */
    }

    port def HdmiPort specializes VideoPort {
        @MemoIdentity { :>> label = "HDMI port"; }
        doc /* HDMI. The version sets the maximum, so the port states it. */
    }

    port def DisplayPortPort specializes VideoPort {
        @MemoIdentity { :>> label = "DisplayPort port"; }
        doc /* VESA DisplayPort. The version sets the maximum, so the port states it. */
    }

    port def DviPort specializes VideoPort {
        @MemoIdentity { :>> label = "DVI port"; }
        doc /* Digital Visual Interface. */
    }

    port def MipiDsiPort specializes VideoPort {
        @MemoIdentity { :>> label = "MIPI DSI port"; }
        doc /* Display Serial Interface to an embedded panel. */
    }

    port def WirelessPort specializes DigitalPort {
        @MemoIdentity { :>> label = "Wireless port"; }
        doc /* A radio link. The port is the antenna or radio, and nothing is plugged in. */
        attribute :>> portKind default InterfaceKind::network;
    }

    port def WifiPort specializes WirelessPort {
        @MemoIdentity { :>> label = "Wi-Fi port"; }
        doc /* IEEE 802.11. */
    }

    port def BluetoothPort specializes WirelessPort {
        @MemoIdentity { :>> label = "Bluetooth port"; }
        doc /* Bluetooth Classic or Low Energy. */
    }

    port def NfcPort specializes WirelessPort {
        @MemoIdentity { :>> label = "NFC port"; }
        doc /* Near-field communication. */
    }

    port def DiscretePort specializes PhysicalPort {
        @MemoIdentity { :>> label = "Discrete port"; }
        doc /* One level means one of two states: a switch contact or an enable line. */
        attribute :>> portKind default InterfaceKind::digitalSignal;
    }

    port def PulsePort specializes PhysicalPort {
        @MemoIdentity { :>> label = "Pulse port"; }
        doc /* The information is in the timing of edges: PWM, step and direction, an encoder. */
        attribute :>> portKind default InterfaceKind::digitalSignal;
    }

    port def PowerPort specializes PhysicalPort {
        @MemoIdentity { :>> label = "Power port"; }
        doc /* Energy is delivered, not information. */
        attribute :>> portKind default InterfaceKind::power;
    }

    port def MainsPowerPort specializes PowerPort {
        @MemoIdentity { :>> label = "Mains power port"; }
        doc /* Alternating current from the building supply. */
    }

    port def DcSupplyPort specializes PowerPort {
        @MemoIdentity { :>> label = "DC supply port"; }
        doc /* Direct current from a supply, a battery or another part. */
    }

    // ─── Connecting hardware ─────────────────────────────────────────────
    //
    // Hardware is parts with ports. A port on one part is joined to a port on
    // another by a PhysicalInterface, and what crosses it is a PhysicalFlow.
    // They are the hardware-layer counterparts of LogicalInterface and
    // LogicalExchange, and of SoftwareInterface: the same shape, but each
    // states only what its layer can, so a hardware interface is never
    // described in terms of a software API or a logical content kind.
    //
    // The interface is the CONTRACT (an `interface` usage joins two specific
    // ports; the def says what kind of link it is). The plug, cable, header
    // or tube that physically carries it is a part of its own (Cable,
    // PhysicalConnectorPart, ...), related to the interface by a
    // ConnectionBinding allocation. PhysicalPort.connectorType names what a
    // port exposes.
    //
    //     part pump {
    //         out port pMotorDrive : PhysicalPort { out item drive; }
    //     }
    //     part driver {
    //         in port pMotorIn : PhysicalPort { in item drive; }
    //     }
    //     part motorHarness : Cable;
    //     interface cnMotorDrive : PhysicalInterface
    //         connect pump.pMotorDrive to driver.pMotorIn {
    //         attribute :>> signalingKind = SignalingKind::pulse;
    //         attribute :>> nominalVoltageV = 3.3 [V];
    //     }
    //     flow flMotorDrive : PhysicalFlow
    //         from pump.pMotorDrive.drive to driver.pMotorIn.drive {
    //         attribute :>> quantity = "step pulses";
    //     }
    //     allocation cbMotorDrive : ConnectionBinding
    //         allocate cnMotorDrive to motorHarness;
    interface def PhysicalInterface specializes Interface {
        @MemoIdentity { :>> label = "Physical interface"; }
        // analog, digital, discrete, pulse or power transfer. Fill in the
        // descriptors that kind needs: a bit rate and protocol for digital,
        // a frequency for pulse. An analog signal's range is a constraint on
        // the type of the attribute that holds it, as every range is.
        attribute signalingKind : SignalingKind;
        attribute mediumKind : PhysicalMediumKind;
        attribute electricalStandard : String;
        attribute nominalVoltageV : ElectricPotentialDifferenceValue[0..1];
        attribute nominalCurrentA : ElectricCurrentValue[0..1];
        attribute bitRateBps : BinaryDigitRateValue[0..1];
        attribute connectorStandard : String;
        end sourcePort : PhysicalPort;
        end targetPort : PhysicalPort;
    }

    // What crosses a physical interface, as a quantity: a voltage, a
    // current, a pressure, a force, a flow of fluid.
    abstract flow def PhysicalFlow {
        @MemoIdentity { :>> label = "Physical flow"; }
        attribute nominalValue : Quantities::ScalarQuantityValue[0..1];
    }

    // The concrete flow a model types its physical flows by; a concrete `flow def` declares its two ends.
    flow def PhysicalTransfer specializes PhysicalFlow {
        @MemoIdentity { :>> label = "Physical transfer"; }
        end source;
        end target;
    }
}
