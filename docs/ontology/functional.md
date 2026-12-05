# Functional layer

<!-- layer-element-overview:start -->
[![All elements in the functional layer, grouped by purpose, with their SysML kinds and parent types.](../assets/ontology/elements-functional.svg){ .memo-presentation-graphic }](../assets/ontology/elements-functional.svg)

[How to read the diagrams](foundations/index.md#how-to-read-the-figures).

[Open the diagram](../assets/ontology/elements-functional.svg) · [Download the editable diagrams](../assets/ontology/layer-element-overviews.drawio)
<!-- layer-element-overview:end -->

<!-- element-reference:start -->
## Element reference

### Functions and routes

| Element | Description | Declaration |
| --- | --- | --- |
| [`MemoFunction`](#memofunction) | The abstract action family carrying functional classification, trigger and criticality information. | [API](../sysml-api/architecture/functional/functions/memo_functions.md#memofunction) |
| [`SystemFunction`](#systemfunction) | Behavior required of the system as a whole, before assigning it to one responsible component. | [API](../sysml-api/architecture/functional/functions/memo_functions.md#systemfunction) |
| [`ComponentFunction`](#componentfunction) | Behavior assigned to exactly one responsible component. | [API](../sysml-api/architecture/functional/functions/memo_functions.md#componentfunction) |
| [`FunctionalFlow`](#functionalflow) | A reusable ordered route through usages of existing functions. | [API](../sysml-api/architecture/functional/functions/memo_functions.md#functionalflow) |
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

The [SysML API](../sysml-api/index.md) also lists relationship definitions and enumeration values.
<!-- element-reference:end -->

The functional layer describes what the system must do. Start with the device actions needed by an operational scenario, then divide them into functions with defined inputs and outputs. Allocation identifies which components will perform those functions.

For a condition monitor, the functions include acquiring a reading, checking it and producing an indication. This page explains their decomposition, exchanges, operating states and behavioral requirements.


## Decompose and allocate functions

<a id="memofunction"></a>

`MemoFunction` is the abstract function family. It provides `actionKind`, the verb such as sense or compute, and `functionCategory`, the domain grouping such as monitoring or protection. These describe different aspects of the same responsibility.

<a id="systemfunction"></a>

<a id="componentfunction"></a>

A `SystemFunction` describes responsibility at the system level. Allocation can remain open while the architecture develops. A `ComponentFunction` describes responsibility accepted by exactly one component. Native allocation identifies that component; CR-ONT-074 requires a single allocation target for a component function.

<a id="functionalroot"></a>

Each system has an explicit parent function identified by `FunctionalRoot`. Write that typed dependency from the system to its root `SystemFunction`. Native nested actions describe the breakdown beneath it. The root link and ordinary function allocations answer different questions.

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

<a id="functionalexchange"></a>

<a id="functionaltransfer"></a>

Inputs and outputs are native action parameters. Give each parameter a type that describes its content. `FunctionalExchange` is the abstract family for the transfer between parameters. Use the concrete `FunctionalTransfer` for a typed named flow from an output feature to an input feature.

The transfer itself is the edge. It can carry a flow kind, latency budget, stale-data limit and integrity information. The route can carry an end-to-end budget. Recording these values states the design intent; analysis or verification must establish whether the implementation meets them.

For example, connect the sensing output to the evaluation input using the same reading type. If evaluation also needs a quality verdict, declare that as a separate input and connect its producer. Ordering the functions alone does not specify these data transfers.

<a id="state"></a>

## State which behavior is available

<a id="statemachine"></a>

<a id="transition"></a>

A monitor can be in standby, measuring or fault handling. Use `StateMachine` and native transitions to describe such states and their permitted changes. Individual states use `MemoState`; `stateKind` distinguishes modes from logical states. The diagram's “State” and “Transition” are SysML concepts, not additional MEMO part definitions.

<a id="transitionrecord"></a>

`TransitionRecord` adds traceable prose to a native transition: an identifier, source reference and summaries of the trigger, guard and effect. Keep executable triggers and guards in native `accept` and `if` clauses. A summary does not execute the transition.

<a id="modeconfiguration"></a>

`ModeConfiguration` identifies the active `MemoState` for a selectable configuration. Its `activeMode` reference points to that state. It does not replace the state machine or establish the transition that reaches the mode.

The current rule set has an unresolved conflict about states performing functions. Keep that distinction visible instead of teaching an unchecked state-performance pattern as validated usage.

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

Follow the [functional walkthrough](../tutorials/architecture/functional/index.md) to develop a complete example. Use the [functional API](../sysml-api/architecture/functional/functions/memo_functions.md) for exact declarations. The diagram's general “Function” means `SystemFunction` or `ComponentFunction` in the current ontology.
