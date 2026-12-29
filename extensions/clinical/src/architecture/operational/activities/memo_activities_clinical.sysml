package memo_architecture_operational_activities_clinical {
    private import memo_core_stdlib_quantities::*;
    private import Metaobjects::SemanticMetadata;
    private import ScalarValues::*;
    private import memo_core_common::*;
    private import memo_core_relationships::*;
    private import memo_architecture_operational_context_actors::*;
    private import memo_architecture_operational_context_use_context::*;
    private import memo_architecture_operational_scenarios::Scenario;
    private import memo_architecture_operational_activities::*;

    // A step of the procedure: high level, and the same whatever system is used. It opens into an
    // `OperationalWorkflow` only where a system takes part in it. A step without one is complete.
    action def ClinicalStep specializes ScenarioStep {
        @MemoIdentity { :>> label = "Clinical step"; }
    }
}
