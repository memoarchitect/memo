// The modeling steps of the operational layer: its rows on the method map, the work done there, and the steps with what
// completes each. A methodology uses them by importing this package.
package memo_modeling_steps_operational {
    private import ScalarValues::*;
    private import memo_core_elements::*;
    private import memo_core_enumerations_core::*;
    private import memo_viewpoints_stakeholders_concerns::*;
    private import memo_modeling_steps::*;
    private import memo_viewpoints_catalog_operational::*;
    private import memo_viewpoints_context_context_viewpoint::*;
    private import memo_viewpoints_operational_operational_viewpoint::*;

    // ── On the method map ────────────────────────────────────────────────────

    part layerContext : MethodLayer {
        attribute :>> elementKinds = ("OperationalParticipant", "User", "MemoActor", "OperationalEntity", "IntendedUse", "UseContext", "UseEnvironment");
        @MemoIdentity { :>> providedId = "ROW-ARC-0"; :>> label = "Context"; }
        doc /* Who and what is around it: users, organizations, external systems. */
        attribute :>> axis = MethodAxisKind::architecture;
        attribute :>> stages = (WorkflowStageKind::context);
        ref :>> layerViewpoints = (vpSystemContext, contextViewpoint);
    }

    part taskOperationalWork : MethodWorkTask {
        @MemoIdentity { :>> label = "Operational"; }
        attribute :>> taskKind = MethodTaskKind::decomposition;
        attribute :>> primary = true;
        attribute :>> taskLevel = "operational";
        attribute :>> taskSubjectKind = "OperationalUseCase";
        attribute :>> taskWorkflowKind = "OperationalWorkflow";
        attribute :>> taskScenarioKind = "OperativeScenario";
        attribute :>> taskStepKind = "OperativeAction";
        attribute :>> taskRelationshipKind = "realizesUseCase";
        attribute :>> objectiveDescription = "Describe how the work is done with this system: its use cases, workflows, scenarios and activities. Each workflow refines a clinical step, and its steps are carried out by functions.";
        attribute :>> reviewDescription = "Review each use case, its workflows, nominal and alternate paths, and the steps in each path.";
        ref :>> taskViewpoint = vpScenario;
    }

    part layerOperational : MethodLayer {
        attribute :>> workbench = "operational";
        ref :>> workTasks = taskOperationalWork;
        attribute :>> elementKinds = ("ScenarioStep", "OperativeAction", "TaskDifficultyAssessment", "OperationalParticipant", "User", "MemoActor", "UseContext", "UseEnvironment", "Scenario", "OperativeScenario", "IntendedUse", "OperationalEntity", "OperationalCapability", "UseCase", "OperationalUseCase", "Workflow", "OperationalWorkflow", "WorkflowResource");
        @MemoIdentity { :>> providedId = "ROW-ARC-1"; :>> label = "Operational"; }
        doc /* What users need to accomplish. */
        attribute :>> axis = MethodAxisKind::architecture;
        attribute :>> stages = (WorkflowStageKind::operational);
        ref :>> layerViewpoints = (vpUseCase, vpOperationalWorkflow, vpScenario, operationalViewpoint);
    }

    // ── Steps ────────────────────────────────────────────────────────────────

    action stepSosUsers : ModelingStep {
        @MemoIdentity { :>> providedId = "STEP-SOS-02"; :>> label = "Name the users and the people around them"; }
        attribute :>> stage = WorkflowStageKind::context;
        attribute :>> level = MethodLevelKind::systemOfSystems;
        ref :>> role = systemArchitect;
        ref :>> guideViewpoint = vpSystemContext;
        attribute :>> outputKinds = ("User");
        attribute :>> objectiveDescription = "Name who uses the systems together: clinicians, patients, service staff. Stakeholders are kept apart from the users.";
        attribute :>> entryCriteria = "Nothing: start here if you know who uses it.";
        attribute :>> exitCriteria = "Each user group is named.";
    }

    action stepSysUsers : ModelingStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-01"; :>> label = "Name the users"; }
        attribute :>> stage = WorkflowStageKind::context;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = systemArchitect;
        ref :>> guideViewpoint = vpSystemContext;
        attribute :>> outputKinds = ("User");
        attribute :>> objectiveDescription = "Name the people who use the system, kept apart from the stakeholders who have a say in it.";
        attribute :>> entryCriteria = "Nothing: start here.";
        attribute :>> exitCriteria = "Each user group is named.";
    }

    action stepSysUseContext : ModelingStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-02"; :>> label = "Describe where it is used"; }
        attribute :>> stage = WorkflowStageKind::context;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = systemArchitect;
        ref :>> guideViewpoint = vpSystemContext;
        attribute :>> outputKinds = ("UseContext");
        attribute :>> objectiveDescription = "Describe the places and conditions the system is used in, and the external systems it works with.";
        attribute :>> entryCriteria = "Nothing: start here.";
        attribute :>> exitCriteria = "Each place of use is described.";
    }

    action stepSysOperational : ModelingStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-03"; :>> label = "State what the system is used for"; }
        attribute :>> stage = WorkflowStageKind::operational;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = systemArchitect;
        ref :>> guideViewpoint = vpUseCase;
        attribute :>> outputKinds = ("UseCase");
        attribute :>> objectiveDescription = "State each use of the system as one use case. Group use cases by including smaller ones; a use case is never a step.";
        attribute :>> entryCriteria = "Nothing: start here.";
        attribute :>> exitCriteria = "Each use of the system is a use case.";
    }

    action stepSysWorkflows : ModelingStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-04"; :>> label = "Analyse the work in workflows"; }
        attribute :>> stage = WorkflowStageKind::operational;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = systemArchitect;
        ref :>> guideViewpoint = vpOperationalWorkflow;
        attribute :>> outputKinds = ("Workflow");
        attribute :>> objectiveDescription = "For each body of work, say who takes part, where, with what equipment, and what they need. Steps go in scenarios.";
        attribute :>> entryCriteria = "A use case helps; the workflow may come first.";
        attribute :>> exitCriteria = "Each use case is realized by a workflow.";
    }

    action stepSysScenarios : ModelingStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-05"; :>> label = "Step through the work in scenarios"; }
        attribute :>> stage = WorkflowStageKind::operational;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = systemArchitect;
        ref :>> guideViewpoint = vpScenario;
        attribute :>> outputKinds = ("OperativeScenario");
        attribute :>> objectiveDescription = "Write the nominal and alternate paths through each workflow, saying who performs each step. An operational activity is realized by functions.";
        attribute :>> entryCriteria = "A workflow helps.";
        attribute :>> exitCriteria = "Each workflow has its nominal scenario.";
    }

    // Recommended order: which step feeds which. It never holds a step back.
    first stepSysUsers then stepSysUseContext;
    first stepSysUseContext then stepSysOperational;
    first stepSysOperational then stepSysWorkflows;
    first stepSysWorkflows then stepSysScenarios;
}
