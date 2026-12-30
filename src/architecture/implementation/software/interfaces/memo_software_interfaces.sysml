// Software C&C ports, interface contracts, exchange items, and port connections.
//
// Relocated from logical/interfaces so the Logical layer holds only logical
// ports, interfaces, connectors, and flows. Concrete software port subtypes
// (`DataPort`, `EventPort`, `EventDataPort`) and `ComponentExchange` specialize
// the upstream AADL library (`externals/sysmlv2-aadl`) by qualified name.
package memo_architecture_implementation_software_interfaces {
    private import AADL;
    private import memo_core_stdlib_quantities::*;
    private import ScalarValues::*;

    private import memo_core_elements::*;
    private import memo_core_enumerations_core::*;
    private import memo_core_enumerations_functional::*;
    private import memo_core_enumerations_implementation::*;

    // Software interaction contracts. Concrete technologies add their
    // protocol roles and message flows; ports remain the endpoints that
    // components actually own.
    abstract interface def SoftwareInterface specializes MemoInterface {
        @MemoIdentity { :>> label = "Software interface"; }
        attribute :>> direction default DirectionKind::inputOutput;
        attribute apiStyle : String;
        attribute schemaReference : String;
    }

    // A typed thing exchanged at a software boundary. Concrete items such as
    // AlarmSignal and FlowCommand specialize this type.
    item def InterfaceItem specializes MemoItem {
        @MemoIdentity { :>> label = "Interface item"; }
        attribute itemKind : InterfaceItemKind;
        attribute semantics : String;
        attribute unit : String;
        attribute encoding : String;
        attribute timestampRequired : Boolean;
        attribute confidentialityClass : String;
        attribute integrityClass : String;
        attribute availabilityClass : String;
        attribute controlType : String[0..1];
        attribute timeoutMs : DurationValue[0..1];
        attribute retryPolicy : String[0..1];
    }

    abstract interface def DataInterface specializes MemoInterface {
        @MemoIdentity { :>> label = "Data interface"; }
        attribute interfaceKind : InterfaceKind;
        attribute protocolSemantics : String;
    }

    // Software boundary port base. Delivery semantics (sampled data vs. queued
    // event vs. queued event-data) are expressed by specializing
    // `SoftwareDataPort`, `SoftwareEventPort`, or `SoftwareEventDataPort`
    // rather than an enum discriminator.
    port def SoftwarePort specializes MemoPort, AADL::Feature {
        @MemoIdentity { :>> label = "Software port"; }
        attribute portKind : InterfaceKind;
        attribute dataTypeName : String;
    }

    // Sampled software data port (overwrites latest value; never queues).
    // Named `SoftwareDataPort` (not `DataPort`) because every SysML v2
    // `port def X` owns an implicit conjugated port `'~X'`; specializing
    // `AADL::DataPort` from a definition with the same simple name would make
    // `'~DataPort'` shadow `AADL::DataPort::'~DataPort'` (KerML
    // validateNamespaceDistinguishability). `alias DataPort` preserves the
    // short name for model authors without creating a second conjugated def.
    port def SoftwareDataPort specializes SoftwarePort, AADL::DataPort {
        @MemoIdentity { :>> label = "Data port"; }
        attribute interfaceType : String;
    }
    alias DataPort for SoftwareDataPort;

    // Queued event signal port with no data payload.
    port def SoftwareEventPort specializes SoftwarePort, AADL::EventPort {
        @MemoIdentity { :>> label = "Event port"; }
    }
    alias EventPort for SoftwareEventPort;

    // Queued event-data port carrying typed message payloads.
    port def SoftwareEventDataPort specializes SoftwarePort, AADL::EventDataPort {
        @MemoIdentity { :>> label = "Event data port"; }
    }
    alias EventDataPort for SoftwareEventDataPort;

    // An interaction between two component ports, specializing AADL's
    // PortConnection while keeping MEMO's identification and exchange metadata.
    // The diamond `source` and `target` ends are merged explicitly.
    interface def ComponentExchange specializes MemoInterface, AADL::PortConnection {
        @MemoIdentity { :>> label = "Component exchange"; }
        attribute exchangeKind : FlowKind;
        attribute timingSemantics : String;
        end :>> MemoInterface::source, AADL::PortConnection::source;
        end :>> MemoInterface::target, AADL::PortConnection::target;
    }
}
