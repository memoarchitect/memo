# Logical layer

<!-- layer-element-overview:start -->
[![All elements in the logical layer, grouped by purpose, with their SysML kinds and parent types.](../assets/ontology/elements-logical.svg){ .memo-presentation-graphic }](../assets/ontology/elements-logical.svg)

[How to read the diagrams](foundations/index.md#how-to-read-the-figures).

[Open the diagram](../assets/ontology/elements-logical.svg) · [Download the editable diagrams](../assets/ontology/layer-element-overviews.drawio)
<!-- layer-element-overview:end -->

<!-- element-reference:start -->
## Element reference

### Systems and components

| Element | Description | Declaration |
| --- | --- | --- |
| [`SystemOfSystems`](#systemofsystems) | A collaboration of independently operated and managed constituent systems. | [API](../sysml-api/architecture/logical/structure/memo_logical_structure.md#systemofsystems) |
| [`System`](#system) | A system boundary containing the subsystems and components that make up the solution. | [API](../sysml-api/architecture/logical/structure/memo_logical_structure.md#system) |
| [`VirtualSystem`](#virtualsystem) | A group of systems that belong together, such as every catheter used with a system. It names its systems by reference and owns nothing. | [API](../sysml-api/architecture/logical/structure/memo_logical_structure.md#virtualsystem) |
| [`Subsystem`](#subsystem) | An internal boundary grouping related subsystems and components. | [API](../sysml-api/architecture/logical/structure/memo_logical_structure.md#subsystem) |
| [`LogicalComponent`](#logicalcomponent) | A solution block with an assigned responsibility and a logical role. | [API](../sysml-api/architecture/logical/structure/memo_logical_structure.md#logicalcomponent) |

### Ports

| Element | Description | Declaration |
| --- | --- | --- |
| [`LogicalPort`](#logicalport) | A logical component's boundary feature for typed inputs, outputs or interactions. | [API](../sysml-api/architecture/logical/structure/memo_logical_structure.md#logicalport) |
| [`DataPort`](#dataport) | A boundary port for data interaction. | [API](../sysml-api/architecture/logical/interfaces/memo_interfaces.md#dataport) |
| [`SensorPort`](#sensorport) | A data port with sensor-specific domain meaning. | [API](../sysml-api/architecture/logical/interfaces/memo_interfaces.md#sensorport) |
| [`CommandPort`](#commandport) | A data port with command-specific domain meaning. | [API](../sysml-api/architecture/logical/interfaces/memo_interfaces.md#commandport) |
| [`SoftwarePort`](#softwareport) | A software-facing boundary port with port-kind and event/data descriptors. | [API](../sysml-api/architecture/logical/interfaces/memo_interfaces.md#softwareport) |

### Interface contracts

| Element | Description | Declaration |
| --- | --- | --- |
| [`Interface`](#interface) | The abstract interface foundation carrying shared contract properties. | [API](../sysml-api/architecture/logical/interfaces/memo_interfaces.md#interface) |
| [`SoftwareInterface`](#softwareinterface) | An abstract interface contract with software API and schema descriptors. | [API](../sysml-api/architecture/logical/interfaces/memo_interfaces.md#softwareinterface) |
| [`DataInterface`](#datainterface) | An abstract interface contract for data interaction. | [API](../sysml-api/architecture/logical/interfaces/memo_interfaces.md#datainterface) |
| [`ComponentExchange`](#componentexchange) | A concrete interface contract joining component ports. | [API](../sysml-api/architecture/logical/interfaces/memo_interfaces.md#componentexchange) |
| [`LogicalInterface`](#logicalinterface) | A logical interface contract between participating ports. | [API](../sysml-api/architecture/logical/structure/memo_logical_structure.md#logicalinterface) |

### Exchanged content and flows

| Element | Description | Declaration |
| --- | --- | --- |
| [`InterfaceItem`](#interfaceitem) | Reusable boundary content with classification and command-related properties. | [API](../sysml-api/architecture/logical/interfaces/memo_interfaces.md#interfaceitem) |
| [`LogicalExchangeItem`](#logicalexchangeitem) | The typed content of a logical interaction, including information, energy or material. | [API](../sysml-api/architecture/logical/structure/memo_logical_structure.md#logicalexchangeitem) |
| [`LogicalExchange`](#logicalexchange) | The abstract logical transfer family. | [API](../sysml-api/architecture/logical/structure/memo_logical_structure.md#logicalexchange) |
| [`LogicalTransfer`](#logicaltransfer) | A concrete named flow between producing and consuming logical features. | [API](../sysml-api/architecture/logical/structure/memo_logical_structure.md#logicaltransfer) |

### Behavior and fault separation

| Element | Description | Declaration |
| --- | --- | --- |
| [`LogicalBehavior`](#logicalbehavior) | A descriptive record of a logical block's behavior and execution semantics. | [API](../sysml-api/architecture/logical/structure/memo_logical_structure.md#logicalbehavior) |
| [`IsolationBoundary`](#isolationboundary) | A record of a separation mechanism between design regions. | [API](../sysml-api/architecture/logical/structure/memo_logical_structure.md#isolationboundary) |
| [`FaultContainmentRegion`](#faultcontainmentregion) | A record of the intended limit of fault propagation and its rationale. | [API](../sysml-api/architecture/logical/structure/memo_logical_structure.md#faultcontainmentregion) |

### Decisions and selectable capabilities

| Element | Description | Declaration |
| --- | --- | --- |
| [`DesignDecision`](#designdecision) | A design choice with status, affected elements, alternatives and a selected variant. | [API](../sysml-api/architecture/decisions/memo_decisions.md#designdecision) |
| [`ProductFeature`](#productfeature) | A selectable capability with required or excluded feature dependencies; declared in the shared variability vocabulary. | [API](../sysml-api/architecture/variability/memo_variability.md#productfeature) |

The [SysML reference](../sysml-api/index.md) also lists relationship definitions and enumeration values.
<!-- element-reference:end -->

The logical layer assigns functions to components and describes how those components interact. It defines system and subsystem boundaries, component responsibilities, ports and interfaces. Hardware and software selections are recorded in the implementation layer.

The monitor example separates sensing from evaluation. An interface connects the sensing output to the evaluation input. This lets the model specify their interaction before choosing a processor or communication mechanism.


## Choose a boundary that matches the responsibility

<a id="logicalcomponent"></a>

`LogicalComponent` is the general block. State its `responsibility` and choose `componentRole` when a channel, data store, control element, user interface or external-system role applies. The role does not create a new hierarchy level.

<a id="system"></a>

<a id="subsystem"></a>

`System` defines a system boundary and can contain systems, subsystems and components. `Subsystem` defines an internal boundary and decomposition. Use these types when their allowed children and boundary meaning matter, rather than encoding “system” or “subsystem” in `componentRole`.

<a id="systemofsystems"></a>

`SystemOfSystems` groups independently operated and managed systems that collaborate on a capability. Record their ownership with `constituentOwnership`. A monitor connected to an independently managed information system can form such a collaboration. A monitor and its own battery do not become a system of systems merely because both are large parts.

<a id="virtualsystem"></a>

`VirtualSystem` groups systems that belong together for a reason you state in `groupingBasis`: a product line, every catheter used with a system, the equipment of one room. It owns nothing. It names its systems by reference (`ref part`), so each system keeps its one place in the structure, and a group can name systems you build beside systems others build, which no system of systems of yours holds. Each system states who builds it with `origin`; the group has none. A system may be named by several groups. A virtual system holds only references to systems and other virtual systems (CR-ONT-123). Choosing one as the workspace shows its own elements and everything its systems hold. It is not the "virtual" system of systems of ISO/IEC/IEEE 21841, which has no central management; model that as a `SystemOfSystems`.

```sysml
part def CatheterFamily specializes VirtualSystem {
    attribute :>> groupingBasis = "Every catheter used with the pump, whoever makes it.";
    ref part ownCatheter : OwnCatheterSystem;            // origin = internal, a constituent of our system of systems
    ref part compatibleCatheter : CompatibleCatheterSystem; // origin = external
}
```

`systemType` records intended realization discipline: logical, software or hardware. It does not change the element's logical-layer classification. Once the actual implementation exists, `RealizedBy` connects the logical component to it.

## Allocate functions without mixing structures

A component's responsibility should agree with the `ComponentFunction` elements allocated to it. Keep the functional breakdown separate from the logical part hierarchy. Native `allocate` makes the connection explicit.

```sysml
package condition_monitor_structure {
    private import memo::*;

    part def ConditionMonitorSystem specializes System;
    part monitor : ConditionMonitorSystem {
        part sensing : LogicalComponent {
            attribute :>> responsibility = "Acquire the condition reading";
            out port readingOut : LogicalPort;
        }
        part evaluation : LogicalComponent {
            attribute :>> responsibility = "Evaluate the condition reading";
            in port readingIn : ~LogicalPort;
        }

        interface readingLink : LogicalInterface
            connect sensing.readingOut to evaluation.readingIn;
    }
}
```

The ports describe where the blocks interact. The interface joins those specific boundary features. Functions can be allocated to either block without being nested inside its part declaration.

## Separate the boundary, contract and content

<a id="logicalport"></a>

<a id="logicalinterface"></a>

A `LogicalPort` is a component's boundary feature. Declare native input or output features on it. A `LogicalInterface` is the contract between the participating ports. It records the kind of content and the agreement between their roles.

<a id="logicalexchangeitem"></a>

Use `LogicalExchangeItem` to define the content crossing a boundary. For the monitor, that could be a reading containing a measured value and its status. Use the same definition at the producer and consumer. Other interactions can carry commands, energy, material, fluid or mechanical force.

<a id="logicalexchange"></a>

<a id="logicaltransfer"></a>

`LogicalExchange` is the abstract transfer family. The concrete `LogicalTransfer` carries content between producing and consuming features. The interface states the contract; the flow states the transfer. A `LogicalConnector` records a structural connection between logical components when that form matches the claim.

<a id="interface"></a>

<a id="softwareinterface"></a>

<a id="datainterface"></a>

<a id="componentexchange"></a>

The shared interface vocabulary also lives here. `Interface` and `MemoInterface` provide contract foundations. `ComponentExchange` is a concrete interface contract between component ports. `DataInterface` is an abstract data-contract family, while `SoftwareInterface` adds software API and schema information. Specialize an abstract interface before using it as a concrete contract.

<a id="interfaceitem"></a>

<a id="dataport"></a>

<a id="sensorport"></a>

<a id="commandport"></a>

<a id="softwareport"></a>

`InterfaceItem` describes reusable exchanged content, including security classifications and command-specific properties. `DataPort` exposes a data boundary. `SensorPort` and `CommandPort` add sensor-domain and command-domain meaning. `SoftwarePort` adds implementation-facing port kind and event/data category. Select a port for its boundary semantics, not because its name sounds similar to the payload.

## Explain safety separation and behavior

A channel can record a `channelRole`, such as monitor, watchdog or independent protection. `IndependentOf` states an independence claim between channels and records its basis. Two similar-looking blocks do not establish independence by themselves.

<a id="isolationboundary"></a>

<a id="faultcontainmentregion"></a>

`IsolationBoundary` records a separation mechanism. `FaultContainmentRegion` records a rationale for limiting fault propagation. These are distinct claims: isolation describes separation, while containment describes what a fault can affect. Neither definition declares a list of enclosed components. A diagram enclosure therefore does not establish membership or demonstrate separation.

<a id="logicalbehavior"></a>

`LogicalBehavior` is a descriptive part record with a behavior summary and execution semantics. Use native actions and states for executable behavior. CR-ONT-078 rejects this record and native state behaviors as children of a logical component. Keep descriptive behavior records alongside the logical structure; do not nest them inside a component to represent executable behavior.

## Design decisions

<a id="designdecision"></a>

`DesignDecision` records a choice and its status. Use `decisionKind` to distinguish architecture or detailed-design concerns. Point `Alternative` dependencies at the actual variants considered and `Selected` at the chosen variant. `Decides` identifies affected elements. `DecisionRecordedInADR` links the explanatory ADR artifact.

For a choice between centralized and distributed processing, declare the alternatives in the model and point the dependencies at them. The decision then identifies the selected design and the record explaining the choice. A later review can find the affected components without matching names in a separate text list.

<a id="productfeature"></a>

`ProductFeature` represents a selectable product capability. It can state required and excluded features. Use native variation and variant constructs for the actual choices. A feature records the capability offered; a decision records why a particular design alternative was chosen.

<a id="logicalsubsystem"></a>

<a id="architecturedecision"></a>

Use separate records for trust boundaries, isolation and fault containment. They describe different restrictions and need different supporting analysis.

The [logical walkthrough](../tutorials/architecture/logical/index.md) develops this structure progressively. The [logical API](../sysml-api/architecture/logical/structure/memo_logical_structure.md) gives the exact field and end types.
