package memo_viewpoints_catalog_clinical {
    private import ScalarValues::*;
    private import memo_core_elements::*;
    private import memo_core_enumerations_core::*;
    private import memo_viewpoints_definitions_diagrams::*;

    viewpoint vpClinicalWorkflow : MemoViewpoint {
        @MemoIdentity { :>> providedId = "VP-CAT-004"; :>> label = "Clinical workflow"; }
        attribute :>> purpose = "Workflow steps, decisions, parallel work, handoffs, and roles.";
        attribute :>> defaultViewKind = DiagramViewKind::actionflow;
    }
}
