package memo_viewpoints_catalog_human_factors {
    private import ScalarValues::*;
    private import memo_core_elements::*;
    private import memo_core_enumerations_core::*;
    private import memo_viewpoints_definitions_diagrams::*;

    viewpoint vpHumanFactors : MemoViewpoint {
        @MemoIdentity { :>> providedId = "VP-CAT-023"; :>> label = "Human factors"; }
        attribute :>> purpose = "Users, tasks, use errors, and hazard-related use scenarios.";
        attribute :>> defaultViewKind = DiagramViewKind::grid;
    }
}
