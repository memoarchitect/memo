# Functional layer

The functional layer describes what the system must do. Start with the device actions needed by an operational scenario, then divide them into functions with defined inputs and outputs. Allocation identifies which components will perform those functions.

For a condition monitor, the functions include acquiring a reading, checking it and producing an indication. This page explains their decomposition, exchanges, operating states and behavioral requirements.

[Element reference and diagram](#element-reference)

## Decompose and allocate functions

<a id="memofunction"></a>

`MemoFunction` is the abstract function family. It provides `actionKind`, the verb such as sense or compute, and `functionCategory`, the domain grouping such as monitoring or protection. These describe different aspects of the same responsibility.

<a id="systemfunction"></a>

<a id="componentfunction"></a>

A `SystemFunction` describes responsibility at the system level. Allocation can remain open while the architecture develops. A `ComponentFunction` describes responsibility accepted by exactly one component. Native allocation identifies that component; CR-ONT-074 requires a single allocation target for a component function.

<a id="functionalroot"></a>

Each system has an explicit parent function identified by `FunctionalRoot`. Write that typed dependency from the system to its root `SystemFunction`. Native nested actions describe the breakdown beneath it. The root link and ordinary function allocations answer different questions.

[![The monitor identifies monitorCondition as its root. The nested action evaluateReading is allocated to processing.](../assets/modeling/function-owner.svg){ .memo-presentation-graphic }](../assets/modeling/function-owner.svg)

```sysml
package condition_monitor_functions {
    private import memo::*;

    part def ConditionMonitorSystem specializes System;
    part monitor : ConditionMonitorSystem;
    part processing : LogicalComponent;

    action monitorCondition : SystemFunction {
        action evaluateReading : ComponentFunction {
            attribute :>> actionKind = ActionKind::compute;
        }
    }

    #FunctionalRoot dependency from monitor to monitorCondition;
    allocate monitorCondition.evaluateReading to processing;
}
```

The nested action belongs to the functional breakdown. The allocation connects it to the responsible solution block. It does not move the function into the logical layer.

## Show the route and what moves along it

<a id="functionalflow"></a>

A functional decomposition identifies the functions, but a particular scenario also needs an order in which they occur. Use `FunctionalFlow` for that route. Each step subsets an existing function, for example `action evaluate :> monitorCondition.evaluateReading;`. Native succession orders the steps. A different route can reuse the function at another named position.

<a id="functionalscenario"></a>

A flow has scenarios, as a workflow does. A `FunctionalScenario` is one ordered path: the nominal path, or an alternate for what the system does when something differs. Nest it in the flow with multiplicity `[0..1]`, because one run of the flow follows one of its scenarios.

<a id="functionalstep"></a>

The steps belong to the scenario. A `FunctionalStep` performs the function that carries it out, and a step that is one function at one position can subset the function instead. `CR-ONT-141` reports a functional step that the flow itself owns.

[![The nominal scenario owns two steps. The sensing step runs before evaluation.](../assets/modeling/function-steps.svg){ .memo-presentation-graphic }](../assets/modeling/function-steps.svg)

```sysml
action flowTakeReading : FunctionalFlow {
    action nominal[0..1] : FunctionalScenario {
        action sense : FunctionalStep { perform fnSense; }
        action evaluate : FunctionalStep { perform fnEvaluate; }
        first sense then evaluate;
    }
}
```

<a id="functionalexchange"></a>

<a id="functionaltransfer"></a>

Inputs and outputs are native action parameters. Give each parameter a type that describes its content. `FunctionalExchange` is the abstract family for the transfer between parameters. Use the concrete `FunctionalTransfer` for a typed named flow from an output feature to an input feature.

The transfer itself is the edge. It can carry a flow kind, latency budget, stale-data limit and integrity information. The route can carry an end-to-end budget. Recording these values states the design intent; analysis or verification must establish whether the implementation meets them.

For example, connect the sensing output to the evaluation input using the same reading type. If evaluation also needs a quality verdict, declare that as a separate input and connect its producer. Ordering the functions alone does not specify these data transfers.

### Model the data, what functions do to it, and how it moves

Five things answer "how does this data get from the sensor to the screen?". Each says one thing, and
they are linked through the functions' inputs and outputs.

| What | Says | Written as |
|---|---|---|
| Data | What the data is: its parts, its forms, what must hold for it. | An item definition that specializes `DataItem`. |
| Functions | What is done to the data. | `in` and `out` item parameters, each typed by exactly the data, part or form the function uses. |
| Data flow | Which output feeds which input. | Worked out from the parameter types. A `FunctionalTransfer` is written only where it is ambiguous. |
| Functional flow | Functions in an order, for a purpose. | A `FunctionalFlow`. It must respect the data flow and may add order of its own. |
| Realization | Where each function runs, and what carries the data between parts. | Allocation of a function to a part, and of a data flow to the interface that carries it. The interface's message type is data too, and a `DataMapping` says which of its fields holds which part. |

How functions are organized (their decomposition) has no bearing on either flow.

**Data.** The item is the whole unit the receiving functions use. For example, a sensor sample is an
item, not the position inside it and not the message that carries it. Parts are features of the item, at any
depth:

[![The path trackingData.tipPose selects the pose inside SensorSample. Signal data is a sibling of tracking data.](../assets/modeling/sample-content.svg){ .memo-presentation-graphic }](../assets/modeling/sample-content.svg)

```sysml
item def TrackingData { item tipPose : Pose; attribute measuredNs : Integer; }
item def SensorSample specializes DataItem {
    item trackingData : TrackingData;
    item signalData : SignalData;
}
```

A path addresses a subset, such as `sample.trackingData.tipPose`. The type at the end of the path says what the
data is. A form is a stage of one unit, and it specializes the unit the function changes. A function that
compensates only tracking gives a compensated `TrackingData`, not a compensated sample. A constraint sits on
the unit it is about, once. It holds for every form, and wherever the unit travels, alone or inside a whole.
MC-001 judges a form against it only where the form gives a value of its own. A leaf value such as
`position.x` is read by functions, tested by constraints and mapped to message fields, but a flow never carries
it on its own.

**Functions operate on exactly what they use.**

[![Acquire supplies a sample. Compensate uses its tracking data. Draw consumes the compensated result.](../assets/modeling/sample-functions.svg){ .memo-presentation-graphic }](../assets/modeling/sample-functions.svg)

```sysml
action def Acquire :> ComponentFunction { out item sample : SensorSample; }
action def Compensate :> ComponentFunction { in item trackingData : TrackingData; out item compensated : CompensatedTracking; }
action def Draw :> ComponentFunction { in item tracking : CompensatedTracking; }
```

**The data flow is worked out.** An output feeds an input when the output's type, or one of its parts at any
depth, is the input's type or a form of it. Here `Acquire` feeds `Compensate` through the sample's tracking
part, and `Compensate` feeds `Draw`. Write a flow only where two outputs could feed one input:

[![The transfer selects trackingData from the sample. The signal data stays outside this transfer.](../assets/modeling/sample-transfer.svg){ .memo-presentation-graphic }](../assets/modeling/sample-transfer.svg)

```sysml
flow sampleTracking : FunctionalTransfer from acquire.sample.trackingData to compensate.trackingData;
```

Links are worked out among the steps of one functional flow, or among the functions declared outside any flow.
CR-ONT-132 reports an input that nothing feeds, and CR-ONT-133 an input that several outputs could feed with no
flow saying which.

**A functional flow orders functions.** Its steps reuse the functions, and successions put them in order. It
does not redefine what the functions take or give. CR-ONT-135 reports a step ordered before the step that gives
it its data.

**Realization.** A function is allocated to the part that runs it. A data flow between functions on different
parts is carried by an interface between those parts:
- a written flow is allocated to that interface, and CR-ONT-130 reports one that is not;
- a worked-out link needs an interface or connection between the parts, and CR-ONT-134 reports one with none.

The topic and its message type belong to the interface. The data flow and the functions never name them.

**Field mapping, once per pair.** A message, a stored record or a file that carries data is a `DataItem` too
(`MessagingMessage` specializes `DataItem`). A `DataMapping` pairs the data with the item that carries it, and
binds each field to the part it holds, at whatever level the field sits:

[![The x coordinate maps to px. The time maps to stampNs.](../assets/modeling/sample-fields.svg){ .memo-presentation-graphic }](../assets/modeling/sample-fields.svg)

```sysml
occurrence def TrackingInPoseStamped :> DataMapping {
    item :>> data : TrackingData;
    item :>> wire : PoseStampedMsg;
    bind data.tipPose.x = wire.px;
    bind data.measuredNs = wire.stampNs;
}
```

Every topic of that message type that carries that data reuses the mapping. A message may hold only some of the
data, and one message may hold fields from several parts. CR-ONT-136 reports a field the mapping
says nothing of.

**End-to-end budgets are on the data path.** An `EndToEndFlow` names the data, the function that first
produces it and the one that last consumes it, and the budget for the path of data flows between them.
CR-ONT-137 reports a budget smaller than the sum of the hop budgets along that path. A budget written on a
`FunctionalFlow` is deprecated, and CR-ONT-131 reports it. The age of the data when it is used is a
constraint on the data itself.

<a id="state"></a>

## State which behavior is available

<a id="statemachine"></a>

<a id="transition"></a>

A monitor can be in standby, measuring or fault handling. Use `StateMachine` and native transitions to describe such states and their permitted changes. Individual states use `MemoState`; `stateKind` distinguishes modes from logical states. Use native SysML states and transitions.

<a id="transitionrecord"></a>

`TransitionRecord` adds traceable prose to a native transition: an identifier, source reference and summaries of the trigger, guard and effect. Keep executable triggers and guards in native `accept` and `if` clauses. A summary does not execute the transition.

<a id="modeconfiguration"></a>

`ModeConfiguration` identifies the active `MemoState` for a selectable configuration. Its `activeMode` reference points to that state. It does not replace the state machine or establish the transition that reaches the mode.

**Current limitation:** CR-ONT-068 rejects a state that performs a function, although an ontology comment describes that pattern. Use the state model for states and transitions, and keep function allocation in the function model. The conflict is recorded for ontology review.

## Behavior trees in a monitor

<a id="behaviortree"></a>
<a id="behaviortreenode"></a>
<a id="behaviortreecontrolnode"></a>
<a id="behaviortreedecoratornode"></a>
<a id="behaviortreeactionnode"></a>
<a id="behaviortreeconditionnode"></a>
<a id="behaviortreesubtree"></a>

A `BehaviorTree` evaluates its nodes at a specified rate. Each evaluation is a *tick*. A control node determines the order in which its children run. In a sequence, each child must succeed before the next one runs.

A condition node can check whether a reading is abnormal. If the check succeeds, an action node invokes the function that requests the indication.

[![A failed condition stops the sequence. A successful condition lets the indication action run.](../assets/modeling/monitor-sequence.svg){ .memo-presentation-graphic }](../assets/modeling/monitor-sequence.svg)

A decorator can change the result of a child or repeat it. A subtree node runs another behavior tree.

## Express obligations on the behavior

<a id="behaviorproperty"></a>

`BehaviorProperty` is a requirement about behavior. It can record an invariant, temporal claim, assumption or guarantee. `propertyKind` states the role of the claim. `languageKind` identifies the language used in `formalExpression`. External-language text is not a SysML expression.

<a id="contract"></a>

For a boolean condition expressible in SysML, use a native constraint in the requirement body. A `Contract` groups assumptions and guarantees for the component named by its native subject. For example, an input-validity assumption can qualify the output behavior the component guarantees. State both so the guarantee is interpreted under the intended conditions.

<a id="timingconstraint"></a>

`TimingConstraint` states a time budget for its `referenceElement`, with minimum and maximum durations and a verification method. The target can be a behavior or a feature, not only a structural part.

Functions inherit native precondition and postcondition constraints through `MemoConstrainedOccurrence`. Use expressions over parameters for conditions that SysML can evaluate. Keep descriptive condition text separate from those executable constraints.

<a id="maxresponsetimeconstraint"></a>

<a id="lockoutintervalconstraint"></a>

`MaxResponseTimeConstraint` declares response and allowed-maximum durations. `LockoutIntervalConstraint` declares elapsed and lockout durations. Their current definitions contain no comparison expressions, so using these types alone does not state or evaluate the required timing condition. The missing expressions are recorded for ontology review.

## Connect the responsibilities to the rest of the model

Operational activities perform the system's functions. Logical components accept functional responsibility. [Implementation](implementation.md) identifies what realizes those components, while [assurance](assurance/index.md) supplies the obligations and evidence.

<a id="function"></a>

Follow the [functional walkthrough](../tutorials/architecture/functional/index.md) to develop a complete example. Use the [functional API](../sysml-api/architecture/functional/functions/memo_functions.md) for exact declarations.

<!-- element-reference:start -->
## Element reference

<!-- layer-element-overview:start -->
[![All elements in the functional layer, grouped by purpose, with their SysML kinds and parent types.](../assets/ontology/elements-functional.svg){ .memo-presentation-graphic }](../assets/ontology/elements-functional.svg)

[How to read the diagrams](foundations/index.md#how-to-read-the-figures).

[Open the diagram](../assets/ontology/elements-functional.svg) · [Download the editable diagrams](../assets/ontology/layer-element-overviews.drawio)
<!-- layer-element-overview:end -->

### Functions and routes

| Element | Description | Declaration |
| --- | --- | --- |
| [`MemoFunction`](#memofunction) | The abstract action family carrying functional classification, trigger and criticality information. | [API](../sysml-api/architecture/functional/functions/memo_functions.md#memofunction) |
| [`SystemFunction`](#systemfunction) | Behavior required of the system as a whole, before assigning it to one responsible component. | [API](../sysml-api/architecture/functional/functions/memo_functions.md#systemfunction) |
| [`ComponentFunction`](#componentfunction) | Behavior assigned to exactly one responsible component. | [API](../sysml-api/architecture/functional/functions/memo_functions.md#componentfunction) |
| [`FunctionalFlow`](#functionalflow) | A reusable ordered route through usages of existing functions. | [API](../sysml-api/architecture/functional/functions/memo_functions.md#functionalflow) |
| [`FunctionalScenario`](#functionalscenario) | One ordered path through a functional flow, nominal or alternate. | [API](../sysml-api/architecture/functional/functions/memo_functions.md#functionalscenario) |
| [`FunctionalStep`](#functionalstep) | One step of a functional scenario, performed by a function. | [API](../sysml-api/architecture/functional/functions/memo_functions.md#functionalstep) |
| [`FunctionalRoot`](#functionalroot) | Metadata marking the dependency from a system to its top-level system function. | [API](../sysml-api/architecture/functional/functions/memo_functions.md#functionalroot) |

### Exchanges

| Element | Description | Declaration |
| --- | --- | --- |
| [`FunctionalExchange`](#functionalexchange) | The abstract flow family carrying transfer kind, latency, staleness and integrity information. | [API](../sysml-api/architecture/functional/functions/memo_functions.md#functionalexchange) |
| [`FunctionalTransfer`](#functionaltransfer) | A concrete named flow connecting producing and consuming function parameters. | [API](../sysml-api/architecture/functional/functions/memo_functions.md#functionaltransfer) |

### States and configurations

| Element | Description | Declaration |
| --- | --- | --- |
| [`StateMachine`](#statemachine) | A native state hierarchy describing modes and transitions with recorded execution semantics. | [API](../sysml-api/architecture/functional/behavior/memo_behavior.md#statemachine) |
| [`ModeConfiguration`](#modeconfiguration) | A selectable configuration referring to its active mode state. | [API](../sysml-api/architecture/functional/behavior/memo_behavior.md#modeconfiguration) |
| [`TransitionRecord`](#transitionrecord) | Metadata recording an identifier and descriptive trigger, guard and effect information for a transition. | [API](../sysml-api/architecture/functional/behavior/memo_behavior.md#transitionrecord) |

### Behavior trees

| Element | Description | Declaration |
| --- | --- | --- |
| [`BehaviorTree`](#behaviortree) | A tree of control, decorator, action and condition nodes, run at a stated tick rate. | [API](../sysml-api/architecture/functional/behavior/memo_behavior.md#behaviortree) |
| [`BehaviorTreeNode`](#behaviortreenode) | The abstract node family, with a registration name and the last tick status. | [API](../sysml-api/architecture/functional/behavior/memo_behavior.md#behaviortreenode) |
| [`BehaviorTreeControlNode`](#behaviortreecontrolnode) | A node that decides the order of its children, such as a sequence or a fallback. | [API](../sysml-api/architecture/functional/behavior/memo_behavior.md#behaviortreecontrolnode) |
| [`BehaviorTreeDecoratorNode`](#behaviortreedecoratornode) | A node that changes the result or the repetition of one child. | [API](../sysml-api/architecture/functional/behavior/memo_behavior.md#behaviortreedecoratornode) |
| [`BehaviorTreeActionNode`](#behaviortreeactionnode) | A leaf node that does work and invokes a function. | [API](../sysml-api/architecture/functional/behavior/memo_behavior.md#behaviortreeactionnode) |
| [`BehaviorTreeConditionNode`](#behaviortreeconditionnode) | A leaf node that checks a condition. | [API](../sysml-api/architecture/functional/behavior/memo_behavior.md#behaviortreeconditionnode) |
| [`BehaviorTreeSubTree`](#behaviortreesubtree) | A node that runs another behavior tree. | [API](../sysml-api/architecture/functional/behavior/memo_behavior.md#behaviortreesubtree) |

### Behavioral and timing requirements

| Element | Description | Declaration |
| --- | --- | --- |
| [`BehaviorProperty`](#behaviorproperty) | A requirement expressing an invariant, temporal property, assumption or guarantee about behavior. | [API](../sysml-api/architecture/functional/behavior/memo_behavior.md#behaviorproperty) |
| [`Contract`](#contract) | A requirement grouping assumptions and guarantees for its subject component. | [API](../sysml-api/architecture/functional/behavior/memo_behavior.md#contract) |
| [`TimingConstraint`](#timingconstraint) | A time budget and verification method associated with a referenced behavior or feature. | [API](../sysml-api/architecture/functional/behavior/memo_behavior.md#timingconstraint) |

### Quantitative constraint definitions

| Element | Description | Declaration |
| --- | --- | --- |
| [`MaxResponseTimeConstraint`](#maxresponsetimeconstraint) | A constraint definition carrying response duration and allowed maximum; the current declaration has no comparison expression. | [API](../sysml-api/architecture/functional/constraints/memo_constraints.md#maxresponsetimeconstraint) |
| [`LockoutIntervalConstraint`](#lockoutintervalconstraint) | A constraint definition carrying elapsed and lockout durations; the current declaration has no comparison expression. | [API](../sysml-api/architecture/functional/constraints/memo_constraints.md#lockoutintervalconstraint) |

The [SysML reference](../sysml-api/index.md) also lists relationship definitions and enumeration values.
<!-- element-reference:end -->
