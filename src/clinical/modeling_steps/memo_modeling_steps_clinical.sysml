// The modeling steps of clinical procedures: its rows on the method map, the work done there, and the steps with what
// completes each. A methodology uses them by importing this package.
package memo_modeling_steps_clinical {
    private import ScalarValues::*;
    private import memo_core_elements::*;
    private import memo_core_enumerations_core::*;
    private import memo_viewpoints_stakeholders_concerns::*;
    private import memo_modeling_steps::*;
    private import memo_modeling_steps_operational::*;
    private import memo_viewpoints_catalog_clinical::*;
    private import memo_viewpoints_catalog_operational::*;

    // ── On the method map ────────────────────────────────────────────────────

    part taskClinicalWork : MethodWorkTask {
        @MemoIdentity { :>> label = "Clinical Procedures"; }
        attribute :>> taskKind = MethodTaskKind::decomposition;
        attribute :>> primary = true;
        attribute :>> taskLevel = "clinical";
        attribute :>> taskSubjectKind = "ClinicalUseCase";
        attribute :>> taskWorkflowKind = "ClinicalWorkflow";
        attribute :>> taskScenarioKind = "ClinicalScenario";
        attribute :>> taskStepKind = "ClinicalStep";
        attribute :>> taskRelationshipKind = "realizesUseCase";
        attribute :>> objectiveDescription = "Describe the clinical procedures: their use cases and the workflows, scenarios and steps that carry them out, independently of a product.";
        attribute :>> reviewDescription = "Review each use case, its workflows, nominal and alternate paths, and the steps in each path.";
        ref :>> taskViewpoint = vpScenario;
    }

    // Clinical work is worked in the operational row, before the work done with one system refines it.
    part layerOperationalClinical : MethodLayerExtension {
        ref :>> extendedLayer = layerOperational;
        ref :>> workTasks = taskClinicalWork;
        attribute :>> elementKinds = ("ClinicalUseCase", "ClinicalWorkflow", "ClinicalScenario", "ClinicalStep");
        ref :>> layerViewpoints = vpClinicalWorkflow;
    }

    // ── Steps ────────────────────────────────────────────────────────────────

    action stepSosUseCases : ModelingStep {
        @MemoIdentity { :>> providedId = "STEP-SOS-03"; :>> label = "State the clinical use cases"; }
        attribute :>> stage = WorkflowStageKind::operational;
        attribute :>> level = MethodLevelKind::systemOfSystems;
        ref :>> role = systemArchitect;
        ref :>> guideViewpoint = vpUseCase;
        attribute :>> outputKinds = ("UseCase");
        attribute :>> objectiveDescription = "State the clinical indications and procedures the systems serve together, each as one use case.";
        attribute :>> entryCriteria = "Nothing: start here if you know the procedures.";
        attribute :>> exitCriteria = "Each clinical procedure is a use case.";
    }

    action stepSosOperational : ModelingStep {
        @MemoIdentity { :>> providedId = "STEP-SOS-04"; :>> label = "Analyse the clinical workflows"; }
        attribute :>> stage = WorkflowStageKind::operational;
        attribute :>> level = MethodLevelKind::systemOfSystems;
        ref :>> role = systemArchitect;
        ref :>> guideViewpoint = vpClinicalWorkflow;
        attribute :>> outputKinds = ("Workflow");
        attribute :>> objectiveDescription = "For each procedure, say who takes part, where, with what, and what they need.";
        attribute :>> entryCriteria = "A clinical use case helps; a workflow may come first.";
        attribute :>> exitCriteria = "Each clinical procedure has a workflow.";
    }

    // Recommended order: which step feeds which. It never holds a step back.
    first stepSosUsers then stepSosUseCases;
    first stepSosUseCases then stepSosOperational;
}
