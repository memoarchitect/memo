// Ontology conformance invariants. Same native pattern as memo_rules_closure:
// `constraint def` bodies with declarative rule metadata
// (`predicateExpression`) evaluated by the external constraint engine.
// Structural invariants (endpoint existence, cycle freedom) are expressed over
// the typed relations — typed references make them checkable.
//
// Operational levels (CR-ONT-093..103). A use case and a workflow are each
// declared at a level by their type: `ClinicalUseCase` and `ClinicalWorkflow`
// are level 1 (clinical, no product, no likelihood, success probability or cost), `OperationalUseCase` and
// `OperationalWorkflow` level 2 (one variant of a platform, which carries
// those numbers). 093 keeps a use case's type and subject in agreement, 103 a
// workflow's type and the use case it `realizesUseCase`, 139 the type of a scenario
// and of a step with what holds it. The level of a step is
// the type of the workflow it sits in, reached from the step by `composes` (a
// step nested in a scenario) or through the scenario that `performs` it (a step
// declared once and used in several); a step outside any workflow has no level
// and is judged by no level rule. Each rule reads a type and the `performs` and
// `realizes` edges the builder already produces. Rule 101, that every variant
// of a `TradeStudy` refines every step compared, reads the study's `hasSubject`
// edges: its subject is the alternatives it analyses. The one-currency rule
// (098) counts the project's `CurrencyUnit` declarations: a unit declared at
// package level is built as a model element, as ISQ and SI declare theirs.
package memo_rules_ontology_core {
    private import ScalarValues::*;

    private import memo_core_consistency_rules::*;
    private import memo_core_enumerations_core::*;

    private import memo_core_elements::*;

    // ─── Structure ───────────────────────────────────────────────────────

    constraint def ContainmentAcyclicRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-001"; }
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "Model";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "Containment/composition relations (Composes) must form no cycles.";
        attribute predicateExpression = "acyclic(composes)";
        constraint { true }
    }

    // ─── Direction is written on the ports, and an exchange has to agree with them ──
    //
    // A port says `in` or `out` (or `inout`), and that is the only place
    // direction is written. A `~` reverses the items inside the port's type. These two rules check the exchange
    // against its ports, so a contradiction cannot be written. Both judge only
    // ends that are ports with a stated direction; a port that says none is not
    // judged.
    constraint def BindingEndsAgreeInDirectionRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "AR-EXCH-001"; }
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "MemoPort";
        attribute evaluator = "architecture";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "A binding makes its two ports one connection point, so they have the direction between them: a boundary port bound to a port of a nested part passes the same direction through. A binding of an in port to an out port joins things that cannot be the same point.";
        attribute predicateExpression = "bindEndsAgreeInDirection";
        // The generic expression evaluator reads a port's attributes, not its stated direction and
        // conjugation, so a function computes the predicate (as for AR-IBD-001).
        constraint { true }
    }
    constraint def ExchangeLeavesOutEntersInRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "AR-EXCH-002"; }
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "MemoPort";
        attribute evaluator = "architecture";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "An interface or a flow between two ports carries its content from the one to the other, so it leaves a port that sends (out or inout) and enters one that receives (in or inout). An exchange that leaves an in port or enters an out port contradicts the ports it joins.";
        attribute predicateExpression = "exchangeLeavesOutEntersIn";
        constraint { true }
    }
    constraint def AllocatedToTargetKindRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-064"; }
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "Model";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "A function is allocated to a part — including a system or actor — as ARCADIA System Analysis requires; a functional exchange is allocated to the interface that carries it: a component exchange, as ARCADIA allocates one, or an implementation interface such as a ROS topic, which carries one hop of a signal's path.";
        attribute predicateExpression = "targetsOf(allocatedTo)->forAll(conformsTo(MemoPart) or conformsTo(MemoInterface))";
        constraint { true }
    }
    constraint def ComposesParentKindRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-065"; }
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "Model";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "A whole in a decomposition is a part, a behaviour, a state machine, a use case with what belongs to it alone, or an item made of items, as data is made of its parts. A requirement does not compose anything.";
        attribute predicateExpression = "sourcesOf(composes)->forAll(conformsTo(MemoPart) or construct == 'action' or construct == 'state' or construct == 'item' or construct == 'use case')";
        constraint { true }
    }
    constraint def ComposesChildKindRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-066"; }
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "Model";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "A part in a decomposition is a part, a behaviour, a state, a port, or an item — a component owns its ports, a workflow owns its steps, and data owns its parts.";
        attribute predicateExpression = "targetsOf(composes)->forAll(conformsTo(MemoPart) or construct == 'action' or construct == 'state' or construct == 'port' or construct == 'item')";
        constraint { true }
    }
    constraint def PrecedesEndKindRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-067"; }
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "Model";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "Precedence orders things that happen: parts or behaviours, at both ends.";
        attribute predicateExpression = "sourcesOf(precedes)->forAll(conformsTo(MemoPart) or construct == 'action') and targetsOf(precedes)->forAll(conformsTo(MemoPart) or construct == 'action')";
        constraint { true }
    }
    constraint def BindsToInterfaceEndKindRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-070"; }
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "Model";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "A port binds to an interface. The bound end is an interface definition, which the former InterfaceElement-typed end could not hold at all — Interface specializes MemoInterface, an interface def, not a part.";
        attribute predicateExpression = "sourcesOf(bindsToInterface)->forAll(conformsTo(InterfaceElement) or construct == 'port') and targetsOf(bindsToInterface)->forAll(conformsTo(InterfaceElement) or construct == 'interface' or construct == 'port')";
        constraint { true }
    }

    // ─── Assurance-trace warnings ────────────────────────────────────────
    // A WARNING, not an error: it describes a trace graph that is suspicious
    // rather than invalid, and a regulated model has legitimate exceptions. It
    // reads `upstream` / `downstream` because the bare relation name is
    // bidirectional.
    //
    // A trace is not redundant when one element satisfies both a requirement
    // and one derived from it: a `derive` does not make its source satisfied,
    // and a response-time requirement derived from "select a drug from the
    // library" says nothing about whether the selector lets you select one.

    constraint def DerivationGapRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-080"; }
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "MemoRequirementElement";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "A requirement that others derive from should itself be justified. If nothing is upstream of it and it is not a stakeholder need, the derivation chain dead-ends at an unexplained requirement — the gap an assessor asks about first. Needs are the legitimate roots, so they are exempt by type rather than by convention.";
        attribute predicateExpression = "downstream(derivesFrom)->isEmpty() or upstream(derivesFrom)->notEmpty() or conformsTo(MemoNeed)";
        constraint { true }
    }

    // ─── A part is declared once ─────────────────────────────────────────
    //
    // Two parts with one name and one type are the same part declared twice
    // when they sit in the same whole, or when one of them sits in none. They
    // are not when both are usages of one definition the model declares, when a
    // relationship joins them (a component and what realizes it), or when each
    // sits in a whole of its own (a fan in each of two cabinets).
    constraint def PartIsDeclaredOnceRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-149"; }
        attribute tailoring = RuleTailoringKind::methodology;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "MemoPart";
        attribute evaluator = "parts";
        attribute severity = RuleSeverityKind::warning;
        attribute rationaleText = "A part is declared once and used where it is needed. A second declaration of the same part takes its own connections, allocations and requirements, so each of the two is incomplete and they drift apart. Use the first one, or give both a shared definition.";
        attribute predicateExpression = "declaredOnce";
        constraint { true }
    }
    constraint def ProjectDeclaresOneCurrencyRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-098"; }
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "Model";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "A project states every amount in one currency, declared once as a currency unit. No conversion between currencies is modelled, so two currency units make every sum across them meaningless.";
        attribute predicateExpression = "allOfKind('CurrencyUnit')->size() <= 1";
        constraint { true }
    }
}
