// Hardware boundary ports, physical interfaces, and physical flows. Moved from
// memo_architecture_realization_physical into Implementation (hardware) so port
// and interface contracts live alongside the hardware components that declare
// them; connector pinouts and physical harness bindings remain a Realization
// concern.
package memo_architecture_implementation_hardware_interfaces {
    private import memo_core_stdlib_quantities::*;
    private import ScalarValues::*;

    private import memo_core_common::*;
    private import memo_core_enumerations::*;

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
        attribute quantity : String;
        attribute unit : String;
        attribute nominalValue : String;
    }

    // The concrete flow a model types its physical flows by; a concrete `flow def` declares its two ends.
    flow def PhysicalTransfer specializes PhysicalFlow {
        @MemoIdentity { :>> label = "Physical transfer"; }
        end source;
        end target;
    }
}
