// Logical behaviour: how a logical component decides what to do, as a state
// machine or a behavior tree.
//
// Both are declared inside the component that runs them. The component
// `perform`s its functions. A state or a tree leaf is abstract and performs
// nothing: it says when a function runs, which is `InvokesFunction`.
package memo_architecture_logical_behavior {
    private import Metaobjects::SemanticMetadata;
    private import memo_core_stdlib_quantities::*;
    private import ScalarValues::*;

    private import memo_core_common::*;
    private import memo_core_enumerations::*;
    private import memo_core_relationships::*;
    private import memo_architecture_functional_functions::*;

    // State machines and their states are SysML v2 states (behaviours), so
    // they derive from the MemoState foundation, not the MemoPart family.
    // The machine carries the execution semantics; its states are MemoState
    // usages told apart by stateKind. A component declares the machine it runs
    // in its own body, or names one declared elsewhere with `exhibit`.
    state def StateMachine :> MemoState {
        @MemoIdentity { :>> label = "State machine"; }
        attribute machineKind : String;
        attribute executionSemantics : String;
    }
    // A configuration is the concrete selection made at a `variation` choice
    // point: it says which mode is active in one selectable arrangement.
    // The reference is typed to the shared native state family so a consumer
    // can navigate from the selected configuration to its governing mode.
    //
    // What runs in a mode is not listed here: the state says it, with the
    // functions its `entry`, `do` and `exit` actions name (`InvokesFunction`).
    part def ModeConfiguration specializes MemoPart {
        @MemoIdentity { :>> label = "Mode configuration"; }
        ref activeMode : MemoState[1];
    }
    // Transitions are native SysML v2 `transition` usages inside the owning
    // state — there is no `part def Transition`, and its `transition` keyword
    // collision is why. A transition usage's definition is always implicit, so
    // it has no MEMO supertype to carry the identification core; this record
    // carries it instead, applied with `@TransitionRecord`.
    //
    // `trigger`, `guardSummary`, and `effectSummary` are prose summaries, not
    // executable semantics: a guard reading "none in source (MEMO extension
    // REQ-X-02 additionally gates therapy on POST)" is a citation. Formal
    // triggers and guards belong in native `accept` and `if`; these stay
    // records so the two are not confused.
    metadata def TransitionRecord {
        attribute id : String;
        attribute trigger : String;
        attribute guardSummary : String;
        attribute effectSummary : String;
        attribute sourceReference : String;
    }

    // From a state or a behavior tree leaf to the function it runs.
    //
    // A state writes it as SysML does, with the action it runs on entering,
    // while active or on leaving, and MEMO reads that as this relation:
    //
    //     state delivering : MemoState { entry fnPrimeLine; do fnDeliverDose; }
    //
    // SysML has no such notation for a tree leaf, so a leaf writes the
    // connection:
    //
    //     connection : InvokesFunction connect tree.root.deliver to fnDeliverDose;
    //
    // The source end is untyped because a state and an action share no type
    // below the metaclasses; CR-ONT-142 says what may be there.
    connection def InvokesFunction :> MemoRelationship {
        @MemoIdentity { :>> label = "Invokes function"; }
        end invokingBehavior :>> source;
        end invokedFunction : MemoFunction :>> target;
    }
    abstract connection invokesFunctionLinks : InvokesFunction[*];
    metadata def <invokesFunction> InvokesFunctionMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::ConnectionDefinition;
        :> annotatedElement : SysML::ConnectionUsage;
        :>> baseType = invokesFunctionLinks meta SysML::Usage;
    }

    // ─── Behavior trees ──────────────────────────────────────────────────
    //
    // The node families are those of BehaviorTree.CPP 4: control, decorator,
    // action, condition and subtree. A tree holds one root node, and a node
    // holds its children (CR-ONT-143). Children are ticked in the order they
    // are declared.
    //
    // A node's ports are SysML parameters: `in`, `out` or `inout` in its body.
    // A blackboard entry is an attribute of the tree, and a port reads or
    // writes it by a `bind` between the two.
    enum def BehaviorTreeControlKind {
        enum sequence;
        enum asyncSequence;
        enum reactiveSequence;
        enum sequenceWithMemory;
        enum fallback;
        enum asyncFallback;
        enum reactiveFallback;
        enum parallelNode;
        enum parallelAll;
        enum ifThenElse;
        enum whileDoElse;
        enum switchNode;
        enum tryCatch;
        enum finallyNode;
    }

    enum def BehaviorTreeDecoratorKind {
        enum inverter;
        enum forceSuccess;
        enum forceFailure;
        enum repeat;
        enum retryUntilSuccessful;
        enum keepRunningUntilFailure;
        enum timeout;
        enum delay;
        enum runOnce;
        enum precondition;
        enum loopNode;
        enum skipUnlessUpdated;
        enum waitValueUpdate;
    }

    action def BehaviorTree :> MemoAction {
        @MemoIdentity { :>> label = "Behavior tree"; }
        attribute treeId : String;
        attribute tickRate : FrequencyValue[0..1];
    }

    // `registrationName` is the name the node's implementation is registered
    // under, when it differs from the name of the usage.
    abstract action def BehaviorTreeNode :> MemoAction {
        @MemoIdentity { :>> label = "Behavior tree node"; }
        attribute registrationName : String;
    }

    action def BehaviorTreeControlNode :> BehaviorTreeNode {
        @MemoIdentity { :>> label = "BT control node"; }
        attribute controlKind : BehaviorTreeControlKind;
        attribute successThreshold : Integer[0..1];
        attribute failureThreshold : Integer[0..1];
    }

    action def BehaviorTreeDecoratorNode :> BehaviorTreeNode {
        @MemoIdentity { :>> label = "BT decorator node"; }
        attribute decoratorKind : BehaviorTreeDecoratorKind;
        attribute numCycles : Integer[0..1];
        attribute numAttempts : Integer[0..1];
        attribute timeoutMs : DurationValue[0..1];
        attribute delayMs : DurationValue[0..1];
        attribute conditionScript : String[0..1];
    }

    // `isAsync`: the action may still be running when its tick returns.
    action def BehaviorTreeActionNode :> BehaviorTreeNode {
        @MemoIdentity { :>> label = "BT action node"; }
        attribute isAsync : Boolean[0..1];
    }

    action def BehaviorTreeConditionNode :> BehaviorTreeNode {
        @MemoIdentity { :>> label = "BT condition node"; }
        attribute conditionExpression : String[0..1];
    }

    action def BehaviorTreeSubTree :> BehaviorTreeNode {
        @MemoIdentity { :>> label = "BT subtree"; }
        attribute subTreeId : String;
        attribute autoRemap : Boolean[0..1];
        ref targetTree : BehaviorTree[0..1];
    }
}
