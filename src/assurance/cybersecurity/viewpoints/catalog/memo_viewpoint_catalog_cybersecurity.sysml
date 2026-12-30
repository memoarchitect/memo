package memo_viewpoints_catalog_cybersecurity {
    private import ScalarValues::*;
    private import memo_core_elements::*;
    private import memo_core_enumerations_core::*;
    private import memo_viewpoints_definitions_diagrams::*;

    viewpoint vpCybersecurity : MemoViewpoint {
        @MemoIdentity { :>> providedId = "VP-CAT-022"; :>> label = "Cybersecurity"; }
        attribute :>> purpose = "Assets, threats, trust boundaries, and security controls.";
        attribute :>> defaultViewKind = DiagramViewKind::general;
    }
}
