// Functional behaviour: behavioural obligations, contracts and timing budgets.
// State machines and behavior trees are how a component behaves, so they are
// in the logical layer (`memo_architecture_logical_behavior`).
//
// A step of the functional layer is a function: a `SystemFunction` or
// `ComponentFunction`, and in a route a step of a `FunctionalFlow` that
// subsets the function it performs. Its control flow is a native `succession`
// (`first a if guard then b`) and its object flow a native `flow`; MEMO
// declares no definition for either.
//
// Per-technology properties belong on the extension type that owns them,
// typed. ROS QoS shows the shape: `attribute def RosQosProfile` has
// reliability, durability, deadline, liveliness and history depth as typed
// fields, so a publisher's offer and a subscriber's request can be compared.
// Where an extension needs to annotate a BASE element rather than declare its
// own type, the SysML-native answer is `metadata def` +
// `Metaobjects::SemanticMetadata`, which is what every MEMO relation carries.
package memo_architecture_functional_behavior {
    private import memo_core_stdlib_quantities::*;
    private import ScalarValues::*;

    private import memo_core_elements::*;
    private import memo_core_enumerations_functional::*;

    // A behavioural obligation, such as an invariant, transition rule, temporal
    // claim, assumption, or guarantee. It is a `requirement def` because that
    // is what it is: a claim the design must meet and a verification case can
    // `verify`.
    //
    // `formalExpression` holds the property in the language `languageKind` names: natural language,
    // a pseudo-formal text, AGREE, LTL or CTL. None of those is a SysML expression (the expression
    // grammar has no temporal operators), so it is text the model carries and a tool of that language
    // reads. A property that IS a boolean expression over features is written as a native
    // `require constraint { … }` in the body, which this requirement def allows, and not here.
    requirement def BehaviorProperty :> MemoRequirementElement {
        @MemoIdentity { :>> label = "Behavior property"; }
        attribute propertyKind : BehaviorPropertyKind;
        attribute languageKind : PropertyLanguageKind;
        attribute formalExpression : String;
    }
    // An assume/guarantee contract on one component, AGREE's shape one to one:
    // the component is the `subject`, each assumption an `assume` member and
    // each guarantee a `require` member naming a BehaviorProperty. The subject
    // is a reference, so a contract can be navigated to its component.
    //
    // This is not the procurement contract of a deliverable; that is a
    // different definition.
    requirement def Contract :> MemoRequirementElement {
        @MemoIdentity { :>> label = "Contract"; }
        subject component : MemoPart;
    }
    // UI scenarios are OperativeScenario usages (nominal or alternate path)
    // scoped to a UI InteractionFlow or operational workflow.

    // A timing budget is an obligation on what it measures, so it is a
    // requirement like BehaviorProperty.
    requirement def TimingConstraint :> MemoRequirementElement {
        @MemoIdentity { :>> label = "Timing constraint"; }
        attribute constraintKind : TimingConstraintKind;
        attribute minMs : DurationValue;
        attribute maxMs : DurationValue;
        // Untyped, the way `InteractsInContext::systemOfInterest` is: what a
        // latency or period is measured against is a behaviour at least as
        // often as it is a structure — a functional flow, an action, a port.
        // `MemoPart[1]` said otherwise and could only ever have held the
        // structural half, which is the same A0 residue that kept
        // `FunctionalFlow` a part def. MEMO has no root above the metaclasses
        // by design, so spanning them means naming none.
        ref referenceElement[1];
        attribute verificationMethod : MemoVerificationMethodKind;
    }
}
