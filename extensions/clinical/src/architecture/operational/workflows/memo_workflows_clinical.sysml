package memo_architecture_operational_workflows_clinical {
    private import Metaobjects::SemanticMetadata;
    private import ScalarValues::*;
    private import memo_core_stdlib_quantities::*;
    private import memo_core_stdlib_money::*;
    private import memo_core_common::*;
    private import memo_core_relationships::*;
    private import memo_architecture_operational_context_actors::*;
    private import memo_architecture_operational_context_use_context::*;
    private import memo_architecture_operational_activities::*;
    private import memo_architecture_operational_use_cases::*;
    private import memo_architecture_operational_workflows::*;

    // A workflow is at the level of the use case it realizes, and says so by its type: a
    // `ClinicalWorkflow` realizes a `ClinicalUseCase` (no product, no cost); an `OperationalWorkflow`
    // realizes an `OperationalUseCase` (one variant, its planned numbers). CR-ONT-103 keeps the two in step.
    part def ClinicalWorkflow specializes Workflow {
        @MemoIdentity { :>> label = "Clinical workflow"; }
    }
}
