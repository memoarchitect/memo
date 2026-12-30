// The modeling steps of the human factors discipline: its rows on the method map, the work done there, and the steps with what
// completes each. A methodology uses them by importing this package.
package memo_modeling_steps_human_factors {
    private import ScalarValues::*;
    private import memo_core_elements::*;
    private import memo_core_enumerations_core::*;
    private import memo_viewpoints_stakeholders_concerns::*;
    private import memo_modeling_steps::*;
    private import memo_viewpoints_catalog_human_factors::*;
    private import memo_viewpoints_usability_usability_viewpoint::*;

    // ── On the method map ────────────────────────────────────────────────────

    part disciplineHumanFactors : MethodLayer {
        attribute :>> elementKinds = ("UseError", "CriticalTask", "HazardRelatedUseScenario");
        @MemoIdentity { :>> providedId = "ROW-ASR-4"; :>> label = "Human factors"; }
        doc /* How people use it safely. */
        attribute :>> axis = MethodAxisKind::assurance;
        attribute :>> stages = (WorkflowStageKind::humanFactors);
        ref :>> layerViewpoints = (vpHumanFactors, usabilityViewpoint);
        attribute :>> standardReference = "IEC 62366-1";
        attribute :>> linkDescription = "use errors in Operational tasks · screens in Implementation";
    }

    // ── Steps ────────────────────────────────────────────────────────────────

    action stepSysUseEnvironment : ModelingStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-29"; :>> label = "Describe the use environment"; }
        attribute :>> stage = WorkflowStageKind::humanFactors;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = usabilityEngineer;
        ref :>> guideViewpoint = vpHumanFactors;
        attribute :>> outputKinds = ("UseEnvironment");
        attribute :>> objectiveDescription = "Describe the conditions people use the device in: light, noise, interruptions, what they wear.";
        attribute :>> entryCriteria = "Nothing: start here.";
        attribute :>> exitCriteria = "Each use environment is described.";
    }

    action stepSysHumanFactors : ModelingStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-30"; :>> label = "Identify the use errors"; }
        attribute :>> stage = WorkflowStageKind::humanFactors;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = usabilityEngineer;
        ref :>> guideViewpoint = vpHumanFactors;
        attribute :>> outputKinds = ("UseError");
        attribute :>> objectiveDescription = "Walk the operational tasks for the use errors people could make, starting with the known use problems.";
        attribute :>> entryCriteria = "Workflows and scenarios help.";
        attribute :>> exitCriteria = "Each known use problem is a use error.";
    }

    // Recommended order: which step feeds which. It never holds a step back.
    first stepSysUseEnvironment then stepSysHumanFactors;
}
