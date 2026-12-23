// Functional architecture. A function is a responsibility: what the system, or
// one of its components, is answerable for. A FunctionalExchange is a typed
// transfer between functions. A function may be realized by human action,
// mechanical design, electrical hardware, software, or a combination. A
// SystemFunction is allocated to a system, a system of systems or a logical
// component; a ComponentFunction to one software or hardware component.
//
// ─── A function is a behaviour ───────────────────────────────────────────
//
// `MemoFunction` and both its specializations are `action def`s: a function is
// a behaviour. Relation ends are metaclass-neutral (CR-ONT-060..073), so a
// function can be satisfied, verified and allocated as one. `actionKind` sits
// on it because it describes the function. `FunctionalFlow` is an `action def`
// for the same reason.
//
// `OperativeAction` is NOT in the function family. It is a separate `action
// def` in the operational layer (memo_architecture_operational_activities): a
// step of the work, which a person or the system performs. The two are joined
// by native `perform`, not by a type: a system-performed operational step
// `perform`s the `SystemFunction` that carries it out, or the `FunctionalFlow`
// it opens into, and a function is performed only from such a step or from a
// `FunctionalFlow`.
//
// `functionCategory` and `actionKind` are NOT two spellings of one axis, and
// merging them would lose information. `actionKind` is the verb — sense,
// compute, actuate, route. `functionCategory` is the domain grouping the
// project argues in — therapy, alarm, platform, protection. A function can be
// `sense` in the `protection` category, and a safety case reasons about both.
//
// ─── A functional exchange is a flow ─────────────────────────────────────
//
// `FunctionalExchange` is an `abstract flow def`, and an exchange is a typed
// named `flow` between function parameters: the edge IS the exchange. A named
// flow carries a qualified id that `allocate`, `satisfy` and the rest resolve,
// so no separate part is needed.
//
// It is `abstract` because a flow definition specializes the association
// `Flows::MessageAction`, and a concrete association must declare its two
// ends (`association-related-types`); here the ends are the usage's
// parameters. A usage says what it carries through the item type of those
// parameters, not with `of`: `of` and `: FunctionalExchange` together declare
// a second `payload`, and a SysML v2 compiler rejects the pair.
//
// ─── System function vs. component function ──────────────────────────────
//
// ARCADIA's functional chain does not stop at the system boundary: system
// functions decompose until each piece is the responsibility of exactly one
// component. MEMO names the two ends of that chain because they obey different
// rules, not because they carry different attributes:
//
//   SystemFunction    — a responsibility of the system as a whole.
//                       Technology-independent. Allocation is OPTIONAL, and a
//                       system function may be realized by several components,
//                       by a human, or by mechanism.
//   ComponentFunction — a responsibility of ONE component: a flowmeter's
//                       "measure flow rate", a subsystem's "arbitrate alarms".
//                       Allocation is MANDATORY and single-valued (CR-ONT-074).
//
// That difference is structural, which is why these are two definitions rather
// than one definition carrying a `functionLevel` enum. An enum member cannot
// change a multiplicity, and "is answerable to exactly one component" is the
// whole content of the concept.
//
// Decomposition and allocation reuse the existing relations and need no new
// ones — `Composes` for the function tree, `AllocatedTo` for the component.
// Both are metaclass-neutral, which is what makes an action-def function
// usable.
package memo_architecture_functional_functions {
    private import memo_core_stdlib_quantities::*;
    private import Metaobjects::SemanticMetadata;
    private import ScalarValues::*;

    private import memo_core_common::*;
    private import memo_core_enumerations::*;
    private import memo_core_relationships::*;
    private import memo_architecture_operational_activities::*;
    private import memo_architecture_operational_scenarios::*;

    metadata def FunctionalRoot :> MemoTypedDependency {
        doc /* The single top-level system function of a System or SystemOfSystems. Its native action decomposition describes that system's functional breakdown. */
        @MemoIdentity { :>> label = "Functional root"; }
    }

    abstract action def MemoFunction specializes MemoAction, MemoConstrainedOccurrence {
        @MemoIdentity { :>> label = "Function"; }
        attribute functionCategory : String;
        attribute actionKind : ActionKind;
        attribute trigger : String;
        // What the function produces, in words: the part the typed `out`
        // parameters cannot say (their type names the item, not that it is
        // debounced, range-checked or timestamped). It does not restate the
        // parameters, and what goes in is the `in` parameters alone.
        attribute outputDescription : String;
        attribute concernKind : ConcernKind;
        attribute criticality : CriticalityKind;
        // The same two values a step of the work carries (`OperativeAction`), planned for this function.
        attribute expectedDuration : DurationValue;
        attribute expectedDifficulty : DemandLevelKind[0..1];
    }

    // A responsibility of the system as a whole. Allocation is optional: a
    // system function that no single component owns is a normal intermediate
    // state of the functional chain, not a defect.
    action def SystemFunction specializes MemoFunction {
        @MemoIdentity { :>> label = "System function"; }
    }

    // Behavior assigned to exactly one component by native allocation.
    // CR-ONT-074 checks that the component function has one allocation target.
    action def ComponentFunction specializes MemoFunction {
        @MemoIdentity { :>> label = "Component function"; }
    }

    // A transfer between two functions, carrying the budgets and assurance
    // attributes a reader needs on the transfer itself. Authored as a typed
    // named flow from an `out` parameter of one function to an `in` parameter
    // of another:
    //
    //     flow lfFlowCommand : FunctionalTransfer
    //         from fnManageInfusion.flowCommandOut to fnCommandPump.flowCommandIn {
    //         attribute :>> latencyBudgetMs = 20.0;
    //     }
    abstract flow def FunctionalExchange {
        @MemoIdentity { :>> label = "Functional exchange"; }
        attribute flowKind : FlowKind;
        attribute latencyBudgetMs : DurationValue;
        attribute staleAfterMs : DurationValue;
        attribute integrityLevel : String;
    }

    // The concrete exchange. A concrete `flow def` must declare its two ends, so this is the member
    // of the family a model types its flows by; the ends are left untyped, as an exchange runs from
    // an `out` parameter of one function to an `in` parameter of another (or between ports).
    flow def FunctionalTransfer specializes FunctionalExchange {
        @MemoIdentity { :>> label = "Functional transfer"; }
        end source;
        end target;
    }

    // A system function enables operational work; it does not perform it.

    // A reusable functional route through system responsibilities. Functional
    // flows are part of functional architecture, never logical structure.
    //
    // An `action def`, like every other behaviour in MEMO. A route through
    // responsibilities is the same shape as the `Workflow` and
    // `OperativeScenario` it sits beside: the scenarios package calls a
    // scenario "a selected path through a workflow (or functional flow)",
    // naming the two as one kind of thing, and its steps are `action def`s
    // already.
    action def FunctionalFlow specializes MemoAction {
        @MemoIdentity { :>> label = "Functional flow"; }
        attribute flowCategory : FunctionalFlowKind;
        // Deprecated: an end-to-end budget belongs to a data path, not to an
        // order of functions. State it as `latencyBudgetMs` on an `EndToEndFlow`
        // that names the data. Kept so existing models still read;
        // CR-ONT-131 reports it.
        attribute endToEndLatencyBudgetMs : DurationValue;
        attribute safetyRelevant : Boolean;
        attribute securityRelevant : Boolean;
    }

    // One ordered path through a functional flow: the nominal path, or an alternate for what the system does
    // when something differs. The flow says what the work is for; its scenarios are the paths, as a
    // workflow's are. Each is written with multiplicity [0..1], because one run of the flow follows one of
    // them:
    //
    //   action flowStartCase : FunctionalFlow {
    //       action nominal[0..1] : FunctionalScenario {
    //           action checkReady : FunctionalStep { perform fnCheckReady; }
    //           action openRecord : FunctionalStep { perform fnOpenRecord; }
    //           first checkReady then openRecord;
    //       }
    //   }
    action def FunctionalScenario specializes MemoAction, MemoConstrainedOccurrence {
        @MemoIdentity { :>> label = "Functional scenario"; }
        attribute scenarioKind : ScenarioKind default ScenarioKind::nominal;
        // Why the system leaves the nominal path, on an alternate.
        attribute trigger : String;
        attribute pathSummary : String;
    }
    // One step of a functional scenario. It `perform`s the function that carries it out. A step that is
    // nothing more than one function performed at this position can be a usage of that function instead.
    action def FunctionalStep specializes MemoAction {
        @MemoIdentity { :>> label = "Functional step"; }
    }
    // A step that is one function performed at one position is an action usage,
    // nested in the scenario, that subsets the function:
    //
    //   action fcPatientBolus : FunctionalFlow {
    //       action nominal[0..1] : FunctionalScenario {
    //           action fcsBolusCommand :> fnManageInfusion { out item flowCommand :> cdFlowCommand; }
    //           action fcsBolusActuate :> fnCommandPump { in item flowCommand :> cdFlowCommand; }
    //           first fcsBolusCommand then fcsBolusActuate;
    //           flow from fcsBolusCommand.flowCommand to fcsBolusActuate.flowCommand;
    //       }
    //   }
    //
    // Each position keeps its own identity and evidence scope. The exchanged
    // item is a directed parameter of the step, and the exchange a `flow`
    // between two steps' parameters. A step's parameters redefine its
    // function's by position.

    // A `FunctionalFlow` involves a function by native `perform`: it performs
    // the function each of its steps subsets, and a flow with no steps performs
    // its functions directly.
}
