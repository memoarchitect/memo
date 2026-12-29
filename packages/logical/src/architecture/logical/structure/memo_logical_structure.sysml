// Logical architecture. Technology-independent structure: what parts of the
// solution exist and how they interact, before committing to software,
// electronics, or mechanics. Redundancy is expressed by typed channel roles
// plus independence constraints — never by duplicating identically named
// components.
package memo_architecture_logical_structure {
    private import AADL;
    private import Metaobjects::SemanticMetadata;
    private import ScalarValues::*;

    private import memo_core_common::*;
    private import memo_core_enumerations_core::*;
    private import memo_core_relationships::*;

    // What a logical connection carries: information and control, but also
    // energy, material, fluid, and mechanical force.
    enum def FlowContentKind {
        enum information;
        enum command;
        enum status;
        enum measurement;
        enum alarm;
        enum configuration;
        enum energy;
        enum material;
        enum fluid;
        enum mechanicalForce;
    }

    enum def ChannelRoleKind {
        enum primary;
        enum secondary;
        enum redundant;
        enum diverse;
        enum monitor;
        enum watchdog;
        enum interlock;
        enum independentProtection;
    }

    // The role a logical component plays. Was a subclass branch
    // (LogicalChannel / LogicalDataStore / LogicalControlElement /
    // LogicalUserInterface / LogicalExternalSystem); now one attribute, because
    // those all share the same relationships and differed only by a couple of
    // descriptive attributes.
    //
    // System / Subsystem / SystemOfSystems are types below, not values here:
    // each admits a different set of children, and a value on an attribute
    // cannot carry containment legality.
    enum def ComponentRoleKind {
        enum channel;
        enum dataStore;
        enum controlElement;
        enum userInterface;
        enum externalSystem;
        enum generic;
    }

    // The discipline a logical block is realized in. Orthogonal to
    // `componentRole`: a subsystem may be software, a system may be hardware,
    // and a block whose realization is not yet decided stays `logical`.
    //
    // This does NOT relocate the element. The block remains logical-layer —
    // MEMO encodes layer by owning package, and this one is
    // memo_architecture_logical_structure. `systemType` records what the block
    // WILL BE realized in, which is a logical-architecture decision made
    // before any software or hardware element exists. Once those elements do
    // exist, AllocatedTo carries the actual allocation and this attribute
    // stays as the stated intent.
    enum def SystemTypeKind {
        enum logical;
        enum software;
        enum hardware;
    }

    // Who builds a system or system of systems: this organisation, or others.
    // Distinct from `componentRole`, which says what a logical component DOES
    // (an `externalSystem` is a role in a context). This says whose it is to
    // build, which decides what the project is responsible for delivering and
    // verifying versus what it only interfaces with.
    enum def SystemOriginKind {
        /** Built by this organisation: the project delivers and verifies it. */
        enum internal;
        /** Built by others: the project interfaces with it and relies on what its maker states. */
        enum external;
    }

    // ─── System hierarchy ────────────────────────────────────────
    // Three types rather than three role values, because they differ in what
    // they may CONTAIN — and containment legality cannot live on an attribute.
    //
    // The allowed children are declared as typed part features, which is how
    // SysML v2 already states "what may be contained". No new relationship is
    // introduced: `Composes` remains the single containment relation for
    // instances, exactly as everywhere else in MEMO. The features below say
    // which types are admissible; Composes records the actual links.

    part def SystemOfSystems specializes LogicalComponent {
        @MemoIdentity { :>> label = "System of systems"; }
        // Constituent systems are independently operated and independently
        // managed, collaborating for a capability none delivers alone
        // (ISO/IEC/IEEE 21841). A connected pump talking to a hospital
        // infusion-management server is one; a pump and its own pole-mounted
        // battery are not — which is why ownership is recorded here and is the
        // attribute that distinguishes an SoS from a merely large system.
        attribute systemBoundaryDescription : String;
        // A short code the system's part numbers are written under (for example GPCA). A label: nothing checks a part number against it.
        attribute systemPrefix : String[0..1];
        attribute origin : SystemOriginKind[0..1];
        attribute constituentOwnership : String;
        // A constituent may itself coordinate systems-of-systems, or it may be
        // an independently operated system. Subsystems and components remain
        // inside one of those constituent systems.
        part constituentSystemOfSystems : SystemOfSystems[0..*];
        part constituentSystem : System[0..*];
    }

    part def System specializes LogicalComponent {
        @MemoIdentity { :>> label = "System"; }
        attribute systemBoundaryDescription : String;
        attribute origin : SystemOriginKind[0..1];
        part system : System[0..*];
        part subsystem : Subsystem[0..*];
    }

    // A group of systems that belong together for a reason the model states
    // (a product line, every catheter used with a system, the equipment of a
    // room). It OWNS nothing: it names its systems by reference (`ref part`),
    // and each system keeps its one place in the structure, so a group can
    // name systems this organisation builds beside ones others build, which
    // no system of systems here holds. A system may be named by several
    // groups. It is a type of its own because it differs in what it may hold:
    // references to systems and to other virtual systems, never a part
    // (CR-ONT-123). It carries no `origin`: each system states its own. Not
    // ISO/IEC/IEEE 21841's "virtual" system of systems, which is one without
    // central management: that is a SystemOfSystems.
    part def VirtualSystem specializes LogicalComponent {
        @MemoIdentity { :>> label = "Virtual system"; }
        attribute systemBoundaryDescription : String;
        /** Why these systems are grouped: a product line, an interface, a place. */
        attribute groupingBasis : String;
        ref part system : System[0..*];
        ref part virtualSystem : VirtualSystem[0..*];
    }

    part def Subsystem specializes LogicalComponent {
        @MemoIdentity { :>> label = "Subsystem"; }
        attribute systemBoundaryDescription : String;
        part subsystem : Subsystem[0..*];
    }

    // One logical component. `componentRole` selects what it is, `systemType`
    // what it is realized in; the role-specific attributes below are all
    // optional so a component carries only the ones its role needs. A channel
    // claiming independence must still be linked by IndependentOf with its
    // basis stated.
    part def LogicalComponent specializes MemoPart {
        @MemoIdentity { :>> label = "Logical component"; }
        attribute componentRole : ComponentRoleKind;
        attribute systemType : SystemTypeKind[0..1];
        attribute responsibility : String;
        attribute decompositionLevel : String;
        ref safetyPartition : IsolationBoundary[0..1];
        // channel (safety role + diversity)
        attribute channelRole : ChannelRoleKind[0..1];
        attribute diversityBasis : String;
        // data store
        attribute persistenceRequirement : String;
        attribute integrityRequirement : String;
        // control element
        attribute controlLaw : String;
        attribute controlledVariable : String;
        // user interface
        attribute interactionSummary : String;
        // external system
        attribute externalOwner : String;
        // Recursive parent-child decomposition: a logical component may be
        // broken down into child logical components.
        part component : LogicalComponent[0..*];
    }

    // A grouping container for components that exposes its own boundary and
    // interfaces without changing parent-child ownership (`Composes`).
    // Components are associated with a container via `#GroupedIn`.
    part def ComponentContainer specializes MemoPart {
        @MemoIdentity { :>> label = "Component container"; }
        /** Why these components are grouped into this container. */
        attribute groupingBasis : String;
    }

    metadata def GroupedIn :> MemoTypedDependency {
        doc /* `#GroupedIn dependency from <component> to <container>;` Associates a component with a ComponentContainer that groups it and exposes container-level interfaces, separate from parent-child composition (`Composes`). */
        @MemoIdentity { :>> label = "Grouped in"; }
    }

    // Boundary features and contracts.
    port def LogicalPort specializes MemoPort, AADL::Feature {
        @MemoIdentity { :>> label = "Logical port"; }
    }
    interface def LogicalInterface specializes Interface {
        @MemoIdentity { :>> label = "Logical interface"; }
        attribute contentKind : FlowContentKind;
        end providerPort : LogicalPort;
        end consumerPort : ~LogicalPort;
    }
    item def LogicalExchangeItem specializes MemoItem {
        @MemoIdentity { :>> label = "Logical exchange item"; }
        attribute contentKind : FlowContentKind;
        attribute semantics : String;
        attribute unit : String;
        attribute encoding : String;
        attribute timestampRequired : Boolean;
    }

    // A typed logical connection between two components' ports.
    connection def LogicalConnector :> MemoRelationship {
        @MemoIdentity { :>> label = "Logical connector"; }
        attribute :>> isConnector = true;
        attribute contentKind : FlowContentKind;
        attribute direction : DirectionKind;
        end sourceComponent : LogicalComponent :>> source;
        end targetComponent : LogicalComponent :>> target;
    }
    abstract connection logicalConnectorLinks : LogicalConnector[*];
    metadata def <logicalConnector> LogicalConnectorMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::ConnectionDefinition;
        :> annotatedElement : SysML::ConnectionUsage;
        :>> baseType = logicalConnectorLinks meta SysML::Usage;
    }
    // A transfer between two ports, carrying what a reader needs to know about
    // the transfer itself. Authored as a typed named flow between the item
    // features the two ports declare, the way `FunctionalExchange` is between
    // function parameters:
    //
    //     part lcMonitor { out port pSpo2Out : LogicalPort { out item spo2 :> spo2Item; } }
    //     flow exSpo2ToGateway : LogicalExchange
    //         from lcMonitor.pSpo2Out.spo2 to lcGateway.pSpo2In.spo2 {
    //         attribute :>> contentKind = FlowContentKind::measurement;
    //     }
    //
    // The flow's ends are those ports, and its payload the item feature on
    // them. It declares no `direction`: the ports say `in` and `out`, and a
    // second writable direction would be a duplicate.
    //
    // The ends are not restricted to `LogicalPort`. A flow may move a specimen
    // or a force between hardware parts, and a flow def that named
    // `LogicalPort` ends would refuse it. `payload` is not declared either: `of
    // <type>` on a usage of a flow def that declares a feature is not
    // distinguishable (namespace distinguishability) from the library's own
    // `payload`, so the payload lives on the ports.
    abstract flow def LogicalExchange {
        @MemoIdentity { :>> label = "Logical exchange"; }
        attribute contentKind : FlowContentKind;
        attribute latencyRequirement : String;
    }

    // The concrete exchange a model types its logical flows by; the ends stay untyped for the reason above.
    flow def LogicalTransfer specializes LogicalExchange {
        @MemoIdentity { :>> label = "Logical transfer"; }
        end source;
        end target;
    }

    // Isolation, fault containment, and trust boundaries.
    part def IsolationBoundary specializes MemoPart {
        @MemoIdentity { :>> label = "Isolation boundary"; }
        attribute boundaryKind : String;
        attribute isolationMechanism : String;
    }
    part def FaultContainmentRegion specializes MemoPart {
        @MemoIdentity { :>> label = "Fault containment region"; }
        attribute containmentRationale : String;
    }

    // Claimed independence between channels (common-cause defense).
    connection def IndependentOf :> MemoRelationship {
        @MemoIdentity { :>> label = "Independent of"; }
        attribute independenceBasis : String;
        end channel : LogicalComponent :>> source;
        end otherChannel : LogicalComponent :>> target;
    }
    abstract connection independentOfLinks : IndependentOf[*];
    metadata def <independentOf> IndependentOfMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::ConnectionDefinition;
        :> annotatedElement : SysML::ConnectionUsage;
        :>> baseType = independentOfLinks meta SysML::Usage;
    }
    // A channel monitoring a component is a native `dependency`: write
    // `dependency <monitorChannel> to <monitoredComponent>;`.

    // ─── SEI Layered Style (Views and Beyond, Ch. 2) ─────────────────────
    //
    // A `Layer` is a logical architectural grouping (e.g. Presentation,
    // Application, Middleware, HAL, Hardware) that does NOT take SysML part
    // ownership of its members. Components keep their one true ownership tree
    // (logical, software, or hardware) and join a layer through `InLayer`,
    // while `AllowedToUse` states the legal dependency direction between
    // layers. Distinct from `MethodLayer` (MEMO's engineering methodology
    // layers: Operational, Functional, Logical, Implementation, Realization).
    part def Layer specializes MemoPart {
        @MemoIdentity { :>> label = "Layer"; }
        attribute responsibility : String;
        attribute layerOrder : Integer[0..1];
        attribute strict : Boolean[0..1];
        part subLayer : Layer[0..*];
    }

    // Places a LogicalComponent, SoftwareElement, or PhysicalElement into a
    // `Layer` without altering its containment tree (validated by CR-ONT-129).
    connection def InLayer :> MemoRelationship {
        @MemoIdentity { :>> label = "In layer"; }
        end member : MemoPart :>> source;
        end layer : Layer :>> target;
    }
    abstract connection inLayerLinks : InLayer[*];
    metadata def <inLayer> InLayerMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::ConnectionDefinition;
        :> annotatedElement : SysML::ConnectionUsage;
        :>> baseType = inLayerLinks meta SysML::Usage;
    }

    // SEI Layered Style dependency contract: elements in `upperLayer` are
    // allowed to use services provided by `lowerLayer`.
    connection def AllowedToUse :> MemoRelationship {
        @MemoIdentity { :>> label = "Allowed to use"; }
        end upperLayer : Layer :>> source;
        end lowerLayer : Layer :>> target;
    }
    abstract connection allowedToUseLinks : AllowedToUse[*];
    metadata def <allowedToUse> AllowedToUseMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::ConnectionDefinition;
        :> annotatedElement : SysML::ConnectionUsage;
        :>> baseType = allowedToUseLinks meta SysML::Usage;
    }

}
