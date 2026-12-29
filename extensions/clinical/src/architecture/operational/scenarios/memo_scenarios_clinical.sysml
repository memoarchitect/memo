package memo_architecture_operational_scenarios_clinical {
    private import Metaobjects::SemanticMetadata;
    private import ScalarValues::*;
    private import memo_core_common::*;
    private import memo_core_relationships::*;
    private import memo_architecture_operational_context_actors::*;
    private import memo_architecture_operational_context_use_context::*;
    private import memo_architecture_operational_activities::*;
    private import memo_architecture_operational_workflows::*;
    private import memo_architecture_operational_use_cases::*;
    private import memo_architecture_operational_scenarios::*;

    // The clinical procedure as one ordered path of clinical steps, whatever system is used. It names no
    // product, so it carries no likelihood.
    action def ClinicalScenario specializes Scenario {
        @MemoIdentity { :>> label = "Clinical scenario"; }
    }
}
