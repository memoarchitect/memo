// Ontology-level viewpoint catalog. Rendering-independent: each viewpoint
// states the concern it frames and the SysML v2 standard view kind it resolves
// to (general | interconnection | actionflow | statetransition | sequence |
// grid | browser | geometry). No renderer semantics here.
package memo_viewpoints_catalog_diagrams {
    private import ScalarValues::*;

    private import memo_core_elements::*;
    private import memo_core_enumerations_core::*;
    private import memo_viewpoints_definitions_diagrams::*;

    // A cataloged viewpoint: the Viewpoint descriptor plus its default
    // resolution to a standard SysML v2 view kind.

    // ── Content and context ─────────────────────────────────────
    viewpoint vpModelContent : MemoViewpoint {
        @MemoIdentity { :>> providedId = "VP-CAT-001"; :>> label = "Model content"; }
        attribute :>> purpose = "Browse the model tree and package structure.";
        attribute :>> defaultViewKind = DiagramViewKind::browser;
    }
}
