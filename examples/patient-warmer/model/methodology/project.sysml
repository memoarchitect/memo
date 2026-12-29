// Patient warmer: model identity and method binding.
package memo_examples_patient_warmer_project {
    private import memo::*;
    private import memo_methodology::*;
    private import ScalarValues::*;

    // The project's own content, imported so the catalog is one reachable
    // closure from a single entrypoint.
    private import memo_examples_patient_warmer_viewpoints_logical_views_patient_warmer_overview::*;

    part projectBinding : ModelMethodBinding {
        @MemoIdentity { :>> providedId = "PMB-PATIENT-WARMER-001"; :>> label = "Patient warmer model method binding"; }
        attribute :>> modelName = "Patient Warmer";
        ref :>> selectedMethodology = mdDefaultDefinition;
        attribute :>> scopeMode = ScopeModeKind::explicit;
    }
}
