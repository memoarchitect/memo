// What the assurance disciplines have in common on the method map: additions to rows, and steps with what
// completes each. A methodology uses them by importing this package.
package memo_modeling_steps_assurance {
    private import ScalarValues::*;
    private import memo_core_elements::*;
    private import memo_core_enumerations_core::*;
    private import memo_viewpoints_stakeholders_concerns::*;
    private import memo_modeling_steps::*;
    private import memo_modeling_steps_requirements::*;
    private import memo_modeling_steps_human_factors::*;
    private import memo_modeling_steps_verification::*;
    private import memo_viewpoints_catalog_verification::*;
    private import memo_viewpoints_catalog_implementation::*;

    // ── On the method map ────────────────────────────────────────────────────

    // What the architecture and the other disciplines bring to a discipline's row.
    part disciplineRequirementsFeatures : MethodLayerExtension {
        ref :>> extendedLayer = disciplineRequirements;
        attribute :>> elementKinds = ("ProductFeature");
    }
    part disciplineHumanFactorsScreens : MethodLayerExtension {
        ref :>> extendedLayer = disciplineHumanFactors;
        ref :>> layerViewpoints = vpUiFlow;
    }
    part disciplineVerificationClinicalEvaluation : MethodLayerExtension {
        ref :>> extendedLayer = disciplineVerification;
        attribute :>> elementKinds = ("ClinicalEvaluation");
    }

    // ── Steps ────────────────────────────────────────────────────────────────

    action stepSysControlVerification : ModelingStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-33"; :>> label = "Verify the risk controls"; }
        attribute :>> stage = WorkflowStageKind::verificationStage;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = verificationEngineer;
        ref :>> guideViewpoint = vpVerificationCoverage;
        attribute :>> objectiveDescription = "Every risk control is verified for its implementation and its effectiveness.";
        attribute :>> entryCriteria = "Controls exist.";
        attribute :>> exitCriteria = "Each risk control is verified.";
    }
    #LinkedWhen dependency from stepSysControlVerification to memo_rules_closure_risk::RiskControlVerificationRule;

    action stepSysRelease : ModelingStep {
        @MemoIdentity { :>> providedId = "STEP-SYS-35"; :>> label = "Record a release"; }
        attribute :>> stage = WorkflowStageKind::release;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = regulatoryEngineer;
        attribute :>> outputKinds = ("ReleaseRecord");
        attribute :>> objectiveDescription = "Release the system: its part number, revision and the commit it was built from.";
        attribute :>> entryCriteria = "The system is verified.";
        attribute :>> exitCriteria = "The release has a record.";
    }

    // Recommended order: which step feeds which. It never holds a step back.
    first stepSysVerification then stepSysRelease;
}
