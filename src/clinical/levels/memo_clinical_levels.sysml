// The clinical level of work: what the care team does, whatever system is used. Each type is the clinical form of a
// base type in the operational package (memo_architecture_operational), whose own form is the work done with one
// system. A clinical step opens into an operational workflow that refines it, one for each system it is done with.
package memo_extension_clinical_levels {
    private import memo_core_elements::*;
    private import memo_architecture_operational_activities::ScenarioStep;
    private import memo_architecture_operational_scenarios::Scenario;
    private import memo_architecture_operational_use_cases::UseCase;
    private import memo_architecture_operational_workflows::Workflow;

    // A clinical use case has an `OperationalEntity` (the care team, the setting) as its subject and names no product.
    // CR-ONT-093 keeps the declared type and the subject in agreement.
    use case def ClinicalUseCase :> UseCase {
        @MemoIdentity { :>> label = "Clinical use case"; }
    }

    // Realizes a `ClinicalUseCase`: no product, no cost. CR-ONT-103 keeps the two in step.
    part def ClinicalWorkflow specializes Workflow {
        @MemoIdentity { :>> label = "Clinical workflow"; }
    }

    // The clinical procedure as one ordered path of clinical steps, whatever system is used. It names no
    // product, so it carries no likelihood.
    action def ClinicalScenario specializes Scenario {
        @MemoIdentity { :>> label = "Clinical scenario"; }
    }

    // A step of the procedure: high level, and the same whatever system is used. It opens into an
    // `OperationalWorkflow` only where a system takes part in it. A step without one is complete.
    action def ClinicalStep specializes ScenarioStep {
        @MemoIdentity { :>> label = "Clinical step"; }
    }
}
