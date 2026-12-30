// Scenario foundation. A scenario is the stepwise sequence of actions that
// completes a workflow's body of work, with its pre- and post-conditions: IEC
// 62366-1's use scenario, a sequence of tasks by a user in a use environment
// and the device's responses. It is where the steps are; the workflow it is
// nested in is the analysis of that work. A scenario is nominal or alternate,
// so a nominal scenario and its alternates are siblings in their workflow. A
// step used in several scenarios is one action def used in each, never copied.
// An actual or hypothetical execution is a native usage of the scenario, not a
// separate element.
//
// A scenario of a level-1 use case lists steps; a scenario of a level-2 use case lists activities
// (memo_architecture_operational_activities), and `likelihood` is per variant, so a robot and a
// laparoscopic tower have different conversion rates for the same alternate scenario.
package memo_architecture_operational_scenarios {
    private import Metaobjects::SemanticMetadata;
    private import ScalarValues::*;

    private import memo_core_common::*;
    private import memo_core_relationships::*;
    private import memo_architecture_operational_context_actors::*;
    private import memo_architecture_operational_context_use_context::*;
    private import memo_architecture_operational_activities::*;
    private import memo_architecture_operational_workflows::*;
    private import memo_architecture_operational_use_cases::*;

    // A scenario is a nominal path or an alternate (exception/recovery) path.
    // Defaults to nominal.
    enum def ScenarioKind {
        enum nominal;
        enum alternate;
    }

    // A scenario is a `MemoConstrainedOccurrence`: it carries the native `precondition` and
    // `postcondition` constraints a function does, redefined with an expression
    // (`constraint :>> precondition { level >= 0 }`). `preCondition` and `postCondition` below are the
    // same two conditions in words, for what no expression says ("patient assessed"); the constraint
    // is for one that can be checked.
    //
    // A scenario is at the level of the workflow it is nested in, and says so by its type, as the use case
    // and the workflow do: a `ClinicalScenario` is a path of a `ClinicalWorkflow`, an `OperativeScenario` a
    // path of an `OperationalWorkflow`. CR-ONT-139 keeps them in step.
    abstract action def Scenario specializes MemoAction, MemoConstrainedOccurrence {
        @MemoIdentity { :>> label = "Scenario"; }
        attribute scenarioKind : ScenarioKind default ScenarioKind::nominal;
        attribute initialState : String;
        // The nominal scenario of a workflow has the workflow's conditions and repeats none of them.
        // An alternate states what differs for it: its `trigger` (why the team leaves the nominal
        // path), the state it applies in, another ending. A scenario outside a workflow (an attack
        // path, a test procedure) states all of them itself.
        attribute trigger : String;
        attribute preCondition : String;
        attribute expectedResult : String;
        attribute postCondition : String;
        attribute pathSummary : String;
        // The workflow this scenario belongs to is the one it is nested in; a
        // nominal/alternate pair are scenarios of the same workflow,
        // distinguished by scenarioKind — no baseScenario back-ref. Actors are
        // derived from `perform` on the nested steps, not listed.
        ref useContext : UseContext[0..1];
    }
    // One path of the work done with a system. A threat, verification or hazard-related use scenario is about
    // a product, so it is one of these.
    action def OperativeScenario specializes Scenario {
        @MemoIdentity { :>> label = "Operative scenario"; }
        // How likely this path is, among the workflow's scenarios, for the variant it belongs to
        // (a robot and a laparoscopic tower do not convert to open at the same rate); level 2 only.
        attribute likelihood : ProbabilityValue[0..1];
        // Deprecated in 1.3, removed in 2.0: a scenario says what every scenario has, and a discipline's own type
        // says the rest. A `Requirement` states the first three, an `AttackPath` the next three, a `TestScenario`
        // the two after them, and a `HazardRelatedUseScenario` the last.
        attribute actorDescription : String;
        attribute assumptionSummary : String;
        attribute guaranteeSummary : String;
        attribute securityObjective : String;
        ref abuseCase : OperativeScenario[0..1];
        // A `ThreatCategoryKind`. The type is in cybersecurity, so it is not named here.
        attribute defaultCategory [0..1];
        attribute verificationEnvironment : String;
        attribute stimulusSummary : String;
        attribute selectionRationale : String;
    }

    // A workflow is composed of one or more scenarios (nominal + alternate
    // paths). An actual execution is a native SysML *usage* of the scenario,
    // not a separate def + relation.

    // The clinical procedure as one ordered path of clinical steps, whatever system is used. It names no
    // product, so it carries no likelihood.
    action def ClinicalScenario specializes Scenario {
        @MemoIdentity { :>> label = "Clinical scenario"; }
    }
}
