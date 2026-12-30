// The modeling steps of the requirements discipline: its rows on the method map, the work done there, and the steps with what
// completes each. A methodology uses them by importing this package.
package memo_modeling_steps_requirements {
    private import ScalarValues::*;
    private import memo_core_elements::*;
    private import memo_core_enumerations_core::*;
    private import memo_viewpoints_stakeholders_concerns::*;
    private import memo_modeling_steps::*;
    private import memo_viewpoints_catalog_requirements::*;
    private import memo_viewpoints_requirements_requirements_viewpoint::*;

    // ── On the method map ────────────────────────────────────────────────────

    part disciplineRequirements : MethodLayer {
        attribute :>> elementKinds = ("RiskDriver", "Requirement", "SystemConstant", "NotificationSpec", "Need");
        @MemoIdentity { :>> providedId = "ROW-ASR-1"; :>> label = "Requirements"; }
        doc /* What the device must do, and why. */
        attribute :>> axis = MethodAxisKind::assurance;
        attribute :>> stages = (WorkflowStageKind::requirements);
        ref :>> layerViewpoints = (vpRequirementsTraceability, requirementsViewpoint);
        attribute :>> linkDescription = "needs from Operational · satisfied by Functional and Logical";
        attribute :>> importable = true;
    }

    // ── Steps ────────────────────────────────────────────────────────────────

    action stepSysNeeds : ModelingStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-19"; :>> label = "State the user needs"; }
        attribute :>> stage = WorkflowStageKind::requirements;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = systemArchitect;
        ref :>> guideViewpoint = vpRequirementsTraceability;
        attribute :>> outputKinds = ("Need");
        attribute :>> objectiveDescription = "State what the users need, each naming who needs it. Imported needs keep their source.";
        attribute :>> entryCriteria = "Nothing: start here, or import.";
        attribute :>> exitCriteria = "Each need names its user.";
    }
    #DoneWhen dependency from stepSysNeeds to memo_rules_closure_requirements::UserNeedIdentifiesUserRule;

    action stepSysRequirements : ModelingStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-20"; :>> label = "Write the requirements"; }
        attribute :>> stage = WorkflowStageKind::requirements;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = systemArchitect;
        ref :>> guideViewpoint = vpRequirementsTraceability;
        attribute :>> outputKinds = ("Requirement");
        attribute :>> objectiveDescription = "Write what the device must do, each derived from a need and satisfied by the design.";
        attribute :>> entryCriteria = "Nothing: start here, or import.";
        attribute :>> exitCriteria = "The requirements are written.";
    }

    // Recommended order: which step feeds which. It never holds a step back.
    first stepSysNeeds then stepSysRequirements;
}
