# Logical layer

The logical layer assigns functions to components and describes how those components interact. It defines system and subsystem boundaries, component responsibilities, ports and interfaces. Hardware and software selections are recorded in the implementation layer.

The monitor example separates sensing from evaluation. An interface connects the sensing output to the evaluation input. This lets the model specify their interaction before choosing a processor or communication mechanism.

[Element reference and diagram](#element-reference)

## Choose a boundary that matches the responsibility

<a id="logicalcomponent"></a>

`LogicalComponent` is the general block. State its `responsibility` and choose `componentRole` when a channel, data store, control element, user interface or external-system role applies. The role does not create a new hierarchy level.

<a id="componentcontainer"></a>

`ComponentContainer` groups components that share a boundary, such as those of one enclosure. State why in `groupingBasis` and place each component with a `#GroupedIn` dependency. The component keeps its parent.

<a id="system"></a>

<a id="subsystem"></a>

`System` defines a system boundary and can contain systems, subsystems and components. `Subsystem` defines an internal boundary and decomposition. Use these types when their allowed children and boundary meaning matter, rather than encoding “system” or “subsystem” in `componentRole`.

<a id="systemofsystems"></a>

`SystemOfSystems` groups independently operated and managed systems that collaborate on a capability. Record their ownership with `constituentOwnership`. A monitor connected to an independently managed information system can form such a collaboration. A monitor and its own battery do not become a system of systems merely because both are large parts.

<a id="virtualsystem"></a>

`VirtualSystem` groups systems that belong together for a reason you state in `groupingBasis`: a product line, every catheter used with a system, the equipment of one room. It owns nothing. It names its systems by reference (`ref part`), so each system keeps its one place in the structure, and a group can name systems you build beside systems others build, which no system of systems of yours holds. Each system states who builds it with `origin`; the group has none. A system may be named by several groups. A virtual system holds only references to systems and other virtual systems (CR-ONT-123). Choosing one as the workspace shows its own elements and everything its systems hold. It is not the "virtual" system of systems of ISO/IEC/IEEE 21841, which has no central management; model that as a `SystemOfSystems`.

[![The group references two systems. Each retains its own origin and owner.](../assets/modeling/catheter-family.svg){ .memo-presentation-graphic }](../assets/modeling/catheter-family.svg)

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

[![The interface readingLink joins the sensing output readingOut to the evaluation input readingIn.](../assets/modeling/reading-ports.svg){ .memo-presentation-graphic }](../assets/modeling/reading-ports.svg)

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

<a id="state"></a>

## State what a component does in each mode

A component performs its functions: write `perform` in its body. A state machine or a behavior tree, declared inside the same component, decides when each function runs. A state is abstract and performs nothing itself, so MEMO records the link from the state to the function as `InvokesFunction`.

<a id="statemachine"></a>

<a id="transition"></a>

Use `StateMachine` and native transitions to describe the states of a component and the permitted changes. Individual states use `MemoState`; `stateKind` distinguishes modes from logical states.

<a id="invokesfunction"></a>

In a state, name the functions with the native SysML actions: `entry` for the function that runs when the state starts, `do` for the function that runs while the state is active, and `exit` for the function that runs when the state ends.

```sysml
package condition_monitor_states {
    private import memo::*;

    action fnEvaluateReading : SystemFunction;
    action fnRaiseAlarm : SystemFunction;

    part evaluation : LogicalComponent {
        perform fnEvaluateReading;
        perform fnRaiseAlarm;

        state evaluationModes : StateMachine {
            state measuring : MemoState { do fnEvaluateReading; }
            state alarming : MemoState { entry fnRaiseAlarm; do fnEvaluateReading; }
            transition first measuring then alarming;
        }
    }
}
```

`perform` in a state body is an error (CR-ONT-068), because the component is what carries the function out.

<a id="transitionrecord"></a>

`TransitionRecord` adds traceable prose to a native transition: an identifier, source reference and summaries of the trigger, guard and effect. Keep executable triggers and guards in native `accept` and `if` clauses. A summary does not execute the transition.

<a id="modeconfiguration"></a>

`ModeConfiguration` identifies the active `MemoState` for a selectable configuration. Its `activeMode` reference points to that state. It does not replace the state machine or establish the transition that reaches the mode.

<a id="behaviortree"></a>

## Decide with a behavior tree

A `BehaviorTree` is another way to decide which function runs next. Its node families are those of [BehaviorTree.CPP](https://www.behaviortree.dev). The model records the tree; it does not run it.

<a id="behaviortreenode"></a>

A tree has one root node. Every node belongs to one of five families, which share the abstract `BehaviorTreeNode`. The nodes inside a node are its children, and they are ticked in the order they are declared. A *tick* is one evaluation of the tree.

<a id="behaviortreecontrolnode"></a>

<a id="behaviortreedecoratornode"></a>

<a id="behaviortreeactionnode"></a>

<a id="behaviortreeconditionnode"></a>

<a id="behaviortreesubtree"></a>

| Node | Children | What it does |
| --- | --- | --- |
| `BehaviorTreeControlNode` | One or more | Chooses which child runs. `controlKind` says how, such as a sequence or a fallback. |
| `BehaviorTreeDecoratorNode` | Exactly one | Changes the result of its child or repeats it. `decoratorKind` says how. |
| `BehaviorTreeActionNode` | None | Runs a function. |
| `BehaviorTreeConditionNode` | None | Checks a condition, with a function or a `conditionExpression`. |
| `BehaviorTreeSubTree` | None | Runs the tree that `targetTree` names. |

A condition node can check whether a reading is abnormal. If the check succeeds, an action node invokes the function that requests the indication:

[![A failed condition stops the sequence. A successful condition lets the indication action run.](../assets/modeling/monitor-sequence.svg){ .memo-presentation-graphic }](../assets/modeling/monitor-sequence.svg)

CR-ONT-143 checks the children. Connect an action or condition node to its function with `InvokesFunction`; CR-ONT-142 rejects that connection from anything but a state or one of these two nodes.

```sysml
package condition_monitor_tree {
    private import memo::*;

    action fnReadingIsValid : SystemFunction;
    action fnAcquireReading : SystemFunction;

    part acquisition : LogicalComponent {
        perform fnReadingIsValid;
        perform fnAcquireReading;

        action acquireTree : BehaviorTree {
            attribute :>> treeId = "AcquireReading";
            attribute lastReading : ScalarValues::Real;

            action root : BehaviorTreeControlNode {
                attribute :>> controlKind = BehaviorTreeControlKind::fallback;

                action isValid : BehaviorTreeConditionNode {
                    in reading : ScalarValues::Real;
                }
                action retry : BehaviorTreeDecoratorNode {
                    attribute :>> decoratorKind = BehaviorTreeDecoratorKind::retryUntilSuccessful;
                    attribute :>> numAttempts = 3;
                    action acquire : BehaviorTreeActionNode {
                        out reading : ScalarValues::Real;
                    }
                }
            }
            bind root.isValid.reading = lastReading;
            bind root.retry.acquire.reading = lastReading;
        }
    }

    connection : InvokesFunction connect acquisition.acquireTree.root.isValid to fnReadingIsValid;
    connection : InvokesFunction connect acquisition.acquireTree.root.retry.acquire to fnAcquireReading;
}
```

A blackboard entry, such as `lastReading`, is an attribute of the tree. A node's ports are native `in`, `out` and `inout` parameters, and a `bind` says which entry each one reads or writes.

## Separate the boundary, contract and content

<a id="logicalport"></a>

<a id="logicalinterface"></a>

A `LogicalPort` is a component's boundary feature. Declare native input or output features on it. A `LogicalInterface` is the contract between the participating ports. It records the kind of content and the agreement between their roles.

<a id="logicalexchangeitem"></a>

Use `LogicalExchangeItem` to define the content crossing a boundary. For the monitor, that could be a reading containing a measured value and its status. Use the same definition at the producer and consumer. Other interactions can carry commands, energy, material, fluid or mechanical force.

<a id="logicalexchange"></a>

<a id="logicaltransfer"></a>

`LogicalExchange` is the abstract transfer family. The concrete `LogicalTransfer` carries content between producing and consuming features. The interface states the contract; the flow states the transfer. A `LogicalConnector` records a structural connection between logical components when that form matches the claim.

### Add an interface type for a project

A project can define its own kind of logical interface. Specialize `LogicalInterface` and give each end a port type of the project. This example defines an image link:

```sysml
--8<-- "docs/assets/modeling/logical-link.sysml:types"
```

`LogicalPort::'~LogicalPort'` is the name of the conjugate of `LogicalPort`. The consumer end of `LogicalInterface` has this type, so the port type for the consumer specializes it. State the items of the consumer port again, with the opposite direction. MEMO counts `ImageInPort` as a logical port in rules, tables and views.

Do not type the consumer end by `~ImagePort`. The conjugate of `ImagePort` does not specialize the conjugate of `LogicalPort`, so the end has two types and the model does not compile.

Use the interface between two components:

```sysml
--8<-- "docs/assets/modeling/logical-link.sysml:use"
```

Software and data ports, software interfaces, and `ComponentExchange` live in [Implementation](implementation.md#connect-software-and-hardware-boundaries), and the abstract `Interface` root lives in Core.

## Group components into architectural layers

<a id="layer"></a>

Use `Layer` when the architecture follows a tiered or layered style (such as Presentation, Application, Middleware, Hardware Abstraction, and Hardware). Following the SEI Views and Beyond Layered Style, a `Layer` owns no components of its own — each `LogicalComponent`, `SoftwareElement`, or `PhysicalElement` keeps its true ownership tree and joins one or more layers through `InLayer` (`CR-ONT-129`). State `layerOrder` and `strict` when layer ordering matters, nest sub-layers with `subLayer`, and record legal dependency directions between layers with `AllowedToUse`.

[![The application layer may use the hardware abstraction layer. The InLayer links show module membership.](../assets/modeling/layer-permission.svg){ .memo-presentation-graphic }](../assets/modeling/layer-permission.svg)

```sysml
package layered_monitor_example {
    private import memo::*;

    part applicationLayer : Layer {
        attribute :>> responsibility = "Therapy logic and clinician workflows.";
        attribute :>> layerOrder = 1;
        attribute :>> strict = true;
    }
    part halLayer : Layer {
        attribute :>> responsibility = "Device drivers and hardware registers.";
        attribute :>> layerOrder = 2;
        attribute :>> strict = true;
    }
    part controlModule : SoftwareModule;
    part driverModule : SoftwareModule;

    connection : InLayer connect controlModule to applicationLayer;
    connection : InLayer connect driverModule to halLayer;
    connection : AllowedToUse connect applicationLayer to halLayer;
}
```

## Explain safety separation

A channel can record a `channelRole`, such as monitor, watchdog or independent protection. `IndependentOf` states an independence claim between channels and records its basis. Two similar-looking blocks do not establish independence by themselves.

<a id="isolationboundary"></a>

<a id="faultcontainmentregion"></a>

`IsolationBoundary` records a separation mechanism. `FaultContainmentRegion` records a rationale for limiting fault propagation. These are distinct claims: isolation describes separation, while containment describes what a fault can affect. Neither definition declares a list of enclosed components. A diagram enclosure therefore does not establish membership or demonstrate separation. Use native actions and states in [Functional](functional.md) for executable behavior.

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

<!-- element-reference:start -->
## Element reference

<!-- layer-element-overview:start -->
[![All elements in the logical layer, grouped by purpose, with their SysML kinds and parent types.](../assets/ontology/elements-logical.svg){ .memo-presentation-graphic }](../assets/ontology/elements-logical.svg)

[How to read the diagrams](foundations/index.md#how-to-read-the-figures).

[Open the diagram](../assets/ontology/elements-logical.svg) · [Download the editable diagrams](../assets/ontology/layer-element-overviews.drawio)
<!-- layer-element-overview:end -->

### Systems and components

| Element | Description | Declaration |
| --- | --- | --- |
| [`SystemOfSystems`](#systemofsystems) | A collaboration of independently operated and managed constituent systems. | [API](../sysml-api/architecture/logical/structure/memo_logical_structure.md#systemofsystems) |
| [`System`](#system) | A system boundary containing the subsystems and components that make up the solution. | [API](../sysml-api/architecture/logical/structure/memo_logical_structure.md#system) |
| [`VirtualSystem`](#virtualsystem) | A group of systems that belong together, such as every catheter used with a system. It names its systems by reference and owns nothing. | [API](../sysml-api/architecture/logical/structure/memo_logical_structure.md#virtualsystem) |
| [`Subsystem`](#subsystem) | An internal boundary grouping related subsystems and components. | [API](../sysml-api/architecture/logical/structure/memo_logical_structure.md#subsystem) |
| [`LogicalComponent`](#logicalcomponent) | A solution block with an assigned responsibility and a logical role. | [API](../sysml-api/architecture/logical/structure/memo_logical_structure.md#logicalcomponent) |
| [`ComponentContainer`](#componentcontainer) | A group of components with its own boundary and interfaces. It leaves each component's parent as it is. | [API](../sysml-api/architecture/logical/structure/memo_logical_structure.md#componentcontainer) |
| [`Layer`](#layer) | A logical architectural tier (SEI Layered Style) grouping logical, software, or hardware elements via `InLayer` without taking ownership. | [API](../sysml-api/architecture/logical/structure/memo_logical_structure.md#layer) |

### States and configurations

| Element | Description | Declaration |
| --- | --- | --- |
| [`StateMachine`](#statemachine) | A native state hierarchy describing modes and transitions with recorded execution semantics. | [API](../sysml-api/architecture/logical/behavior/memo_logical_behavior.md#statemachine) |
| [`ModeConfiguration`](#modeconfiguration) | A selectable configuration referring to its active mode state. | [API](../sysml-api/architecture/logical/behavior/memo_logical_behavior.md#modeconfiguration) |
| [`TransitionRecord`](#transitionrecord) | Metadata recording an identifier and descriptive trigger, guard and effect information for a transition. | [API](../sysml-api/architecture/logical/behavior/memo_logical_behavior.md#transitionrecord) |

### Behavior trees

| Element | Description | Declaration |
| --- | --- | --- |
| [`BehaviorTree`](#behaviortree) | A tree of control, decorator, action and condition nodes, run at a stated tick rate. | [API](../sysml-api/architecture/logical/behavior/memo_logical_behavior.md#behaviortree) |
| [`BehaviorTreeNode`](#behaviortreenode) | The abstract node family, with the name its implementation is registered under. | [API](../sysml-api/architecture/logical/behavior/memo_logical_behavior.md#behaviortreenode) |
| [`BehaviorTreeControlNode`](#behaviortreecontrolnode) | A node that decides the order of its children, such as a sequence or a fallback. | [API](../sysml-api/architecture/logical/behavior/memo_logical_behavior.md#behaviortreecontrolnode) |
| [`BehaviorTreeDecoratorNode`](#behaviortreedecoratornode) | A node that changes the result or the repetition of one child. | [API](../sysml-api/architecture/logical/behavior/memo_logical_behavior.md#behaviortreedecoratornode) |
| [`BehaviorTreeActionNode`](#behaviortreeactionnode) | A leaf node that runs a function. | [API](../sysml-api/architecture/logical/behavior/memo_logical_behavior.md#behaviortreeactionnode) |
| [`BehaviorTreeConditionNode`](#behaviortreeconditionnode) | A leaf node that checks a condition. | [API](../sysml-api/architecture/logical/behavior/memo_logical_behavior.md#behaviortreeconditionnode) |
| [`BehaviorTreeSubTree`](#behaviortreesubtree) | A node that runs another behavior tree. | [API](../sysml-api/architecture/logical/behavior/memo_logical_behavior.md#behaviortreesubtree) |

### Ports

| Element | Description | Declaration |
| --- | --- | --- |
| [`LogicalPort`](#logicalport) | A logical component's boundary feature for typed inputs, outputs or interactions. | [API](../sysml-api/architecture/logical/structure/memo_logical_structure.md#logicalport) |

### Interface contracts

| Element | Description | Declaration |
| --- | --- | --- |
| [`LogicalInterface`](#logicalinterface) | A logical interface contract between participating ports. | [API](../sysml-api/architecture/logical/structure/memo_logical_structure.md#logicalinterface) |

### Exchanged content and flows

| Element | Description | Declaration |
| --- | --- | --- |
| [`LogicalExchangeItem`](#logicalexchangeitem) | The typed content of a logical interaction, including information, energy or material. | [API](../sysml-api/architecture/logical/structure/memo_logical_structure.md#logicalexchangeitem) |
| [`LogicalExchange`](#logicalexchange) | The abstract logical transfer family. | [API](../sysml-api/architecture/logical/structure/memo_logical_structure.md#logicalexchange) |
| [`LogicalTransfer`](#logicaltransfer) | A concrete named flow between producing and consuming logical features. | [API](../sysml-api/architecture/logical/structure/memo_logical_structure.md#logicaltransfer) |

### Fault separation

| Element | Description | Declaration |
| --- | --- | --- |
| [`IsolationBoundary`](#isolationboundary) | A record of a separation mechanism between design regions. | [API](../sysml-api/architecture/logical/structure/memo_logical_structure.md#isolationboundary) |
| [`FaultContainmentRegion`](#faultcontainmentregion) | A record of the intended limit of fault propagation and its rationale. | [API](../sysml-api/architecture/logical/structure/memo_logical_structure.md#faultcontainmentregion) |

### Decisions and selectable capabilities

| Element | Description | Declaration |
| --- | --- | --- |
| [`DesignDecision`](#designdecision) | A design choice with status, affected elements, alternatives and a selected variant. | [API](../sysml-api/architecture/decisions/memo_decisions.md#designdecision) |
| <span id="adrartifact"></span>[`ADRArtifact`](#adrartifact) | The document that explains a design decision. | [API](../sysml-api/architecture/decisions/memo_decisions.md#adrartifact) |
| [`ProductFeature`](#productfeature) | A selectable capability with required or excluded feature dependencies; declared in the shared variability vocabulary. | [API](../sysml-api/architecture/variability/memo_variability.md#productfeature) |

The [SysML reference](../sysml-api/index.md) also lists relationship definitions and enumeration values.
<!-- element-reference:end -->
