// The modeling steps of the verification and validation discipline: its rows on the method map, the work done there, and the steps with what
// completes each. A methodology uses them by importing this package.
package memo_modeling_steps_verification {
    private import ScalarValues::*;
    private import memo_core_elements::*;
    private import memo_core_enumerations_core::*;
    private import memo_viewpoints_stakeholders_concerns::*;
    private import memo_modeling_steps::*;
    private import memo_viewpoints_catalog_verification::*;
    private import memo_viewpoints_verification_verification_viewpoint::*;

    // ── On the method map ────────────────────────────────────────────────────

    part disciplineVerification : MethodLayer {
        attribute :>> elementKinds = ("TestWorkflow", "TestScenario", "TestStep", "VerificationCase", "ValidationCase", "TestRun");
        @MemoIdentity { :>> providedId = "ROW-ASR-5"; :>> label = "Verification and validation"; }
        doc /* How we know it works, and the evidence. */
        attribute :>> axis = MethodAxisKind::assurance;
        attribute :>> stages = (WorkflowStageKind::verificationStage);
        ref :>> layerViewpoints = (vpVerificationCoverage, vpValidationCoverage, vpEvidenceTraceability, verificationViewpoint);
        attribute :>> linkDescription = "verifies requirements, functions, interfaces and controls · validates the use in Operational";
        attribute :>> importable = true;
    }

    // ── Steps ────────────────────────────────────────────────────────────────

    action stepSysVerification : ModelingStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-31"; :>> label = "Write the verification cases"; }
        attribute :>> stage = WorkflowStageKind::verificationStage;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = verificationEngineer;
        ref :>> guideViewpoint = vpVerificationCoverage;
        attribute :>> outputKinds = ("VerificationCase");
        attribute :>> objectiveDescription = "Write how each requirement and control is verified, and by which method.";
        attribute :>> entryCriteria = "Nothing: start here, or import.";
        attribute :>> exitCriteria = "Each case states its method.";
    }
    #DoneWhen dependency from stepSysVerification to memo_rules_closure_verification::VerificationCaseMethodRule;

    action stepSysVerificationTargets : ModelingStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-32"; :>> label = "Give each case what it verifies"; }
        attribute :>> stage = WorkflowStageKind::verificationStage;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = verificationEngineer;
        ref :>> guideViewpoint = vpVerificationCoverage;
        attribute :>> objectiveDescription = "Link each case to the requirements, functions, interfaces and controls it verifies.";
        attribute :>> entryCriteria = "Cases exist; what they verify may come later.";
        attribute :>> exitCriteria = "Each verification case has a target.";
    }
    #LinkedWhen dependency from stepSysVerificationTargets to memo_rules_closure_verification::VerificationCaseTargetRule;

    action stepSysValidation : ModelingStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-34"; :>> label = "Validate the use"; }
        attribute :>> stage = WorkflowStageKind::verificationStage;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = verificationEngineer;
        ref :>> guideViewpoint = vpValidationCoverage;
        attribute :>> outputKinds = ("ValidationCase");
        attribute :>> objectiveDescription = "Show that the device meets the users' needs in its intended use.";
        attribute :>> entryCriteria = "Needs and use cases help.";
        attribute :>> exitCriteria = "Each user need is validated.";
    }

    // Recommended order: which step feeds which. It never holds a step back.
    first stepSysVerification then stepSysVerificationTargets;
}
