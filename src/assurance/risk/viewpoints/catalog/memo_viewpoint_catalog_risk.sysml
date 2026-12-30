package memo_viewpoints_catalog_risk {
    private import ScalarValues::*;
    private import memo_core_elements::*;
    private import memo_core_enumerations_core::*;
    private import memo_viewpoints_definitions_diagrams::*;

    viewpoint vpRiskChain : MemoViewpoint {
        @MemoIdentity { :>> providedId = "VP-CAT-021"; :>> label = "Risk chain"; }
        attribute :>> purpose = "ISO 14971 chain: hazard → hazardous situation → harm with controls.";
        attribute :>> defaultViewKind = DiagramViewKind::general;
    }
}
