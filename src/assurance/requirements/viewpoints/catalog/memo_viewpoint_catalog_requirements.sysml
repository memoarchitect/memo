package memo_viewpoints_catalog_requirements {
    private import ScalarValues::*;
    private import memo_core_elements::*;
    private import memo_core_enumerations_core::*;
    private import memo_viewpoints_definitions_diagrams::*;

    // ── Assurance ───────────────────────────────────────────────
    viewpoint vpRequirementsTraceability : MemoViewpoint {
        @MemoIdentity { :>> providedId = "VP-CAT-020"; :>> label = "Requirements traceability"; }
        attribute :>> purpose = "Needs → requirements → architecture → verification trace matrix.";
        attribute :>> defaultViewKind = DiagramViewKind::grid;
    }
}
