// ─── A family's own method ───────────────────────────────────────────────────
//
// A method the robot-cell family declares for itself, beside the default one
// the library carries: what a test of the Guide reads steps from.
// ─────────────────────────────────────────────────────────────────────────────

export const FAMILY_METHOD = `package robot_cell_family_method {
    private import memo_methodology_workflow::*;
    private import memo_methodology_core::*;
    private import memo_methodology_profiles::*;
    private import memo_core_enumerations::*;
    private import memo_core_common::*;
    private import memo_viewpoints_stakeholders_concerns::*;
    private import memo_viewpoints_catalog::*;
    private import memo_rules_ontology::*;

    action stepFamilyReview : MethodologyWorkflowStep {
        @MemoIdentity { :>> providedId = "FAM-STEP-1"; :>> label = "FamilyReview"; }
        attribute :>> stage = WorkflowStageKind::release;
        attribute :>> level = MethodLevelKind::system;
        ref :>> role = regulatoryEngineer;
        ref :>> guideViewpoint = vpModelContent;
        attribute :>> outputKinds = ("ReleaseRecord");
        #DoneWhen dependency from stepFamilyReview to NestedPartConnectedRule;
    }
    first memo_methodology_profiles::stepSysRelease then stepFamilyReview;

    part mdFamily : MethodologyDefinition {
        @MemoIdentity { :>> providedId = "FAM-METH-1"; :>> label = "FamilyMethod"; }
        ref :>> baseMethodology = mdDefaultDefinition;
    }
    part rvSafety : RoleView {
        ref :>> forStakeholder = safetyEngineer;
        ref :>> shownViewpoint = (vpRiskChain, vpEvidenceTraceability);
    }
}
`;
