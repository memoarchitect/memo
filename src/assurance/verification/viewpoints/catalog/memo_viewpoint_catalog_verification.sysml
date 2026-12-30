package memo_viewpoints_catalog_verification {
    private import ScalarValues::*;
    private import memo_core_elements::*;
    private import memo_core_enumerations_core::*;
    private import memo_viewpoints_definitions_diagrams::*;

    viewpoint vpVerificationCoverage : MemoViewpoint {
        @MemoIdentity { :>> providedId = "VP-CAT-024"; :>> label = "Verification coverage"; }
        attribute :>> purpose = "Verification cases against requirements and functions.";
        attribute :>> defaultViewKind = DiagramViewKind::grid;
    }
    viewpoint vpValidationCoverage : MemoViewpoint {
        @MemoIdentity { :>> providedId = "VP-CAT-025"; :>> label = "Validation coverage"; }
        attribute :>> purpose = "Validation cases against use cases and critical tasks.";
        attribute :>> defaultViewKind = DiagramViewKind::grid;
    }
    viewpoint vpEvidenceTraceability : MemoViewpoint {
        @MemoIdentity { :>> providedId = "VP-CAT-026"; :>> label = "Evidence traceability"; }
        attribute :>> purpose = "Evidence records back to the cases and elements they support.";
        attribute :>> defaultViewKind = DiagramViewKind::grid;
    }
}
