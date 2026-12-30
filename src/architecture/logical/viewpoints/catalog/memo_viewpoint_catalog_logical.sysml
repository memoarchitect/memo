package memo_viewpoints_catalog_logical {
    private import ScalarValues::*;
    private import memo_core_elements::*;
    private import memo_core_enumerations_core::*;
    private import memo_viewpoints_definitions_diagrams::*;

    // ── Logical ─────────────────────────────────────────────────
    viewpoint vpLogicalArchitecture : MemoViewpoint {
        @MemoIdentity { :>> providedId = "VP-CAT-008"; :>> label = "Logical architecture"; }
        attribute :>> purpose = "Logical components, channels, and allocations.";
        attribute :>> defaultViewKind = DiagramViewKind::general;
    }
    viewpoint vpSystemDecomposition : MemoViewpoint {
        @MemoIdentity { :>> providedId = "VP-CAT-009"; :>> label = "System decomposition"; }
        attribute :>> purpose = "Composition hierarchy of the system of interest.";
        attribute :>> defaultViewKind = DiagramViewKind::browser;
    }
    viewpoint vpInternalInterconnection : MemoViewpoint {
        @MemoIdentity { :>> providedId = "VP-CAT-010"; :>> label = "Internal interconnection"; }
        attribute :>> purpose = "Ports, connectors, and exchanges inside a component boundary.";
        attribute :>> defaultViewKind = DiagramViewKind::interconnection;
    }
    viewpoint vpStateMode : MemoViewpoint {
        @MemoIdentity { :>> providedId = "VP-CAT-018"; :>> label = "State and mode"; }
        attribute :>> purpose = "System states, device modes, and transitions.";
        attribute :>> defaultViewKind = DiagramViewKind::statetransition;
    }
    viewpoint vpSequenceInteraction : MemoViewpoint {
        @MemoIdentity { :>> providedId = "VP-CAT-019"; :>> label = "Sequence interaction"; }
        attribute :>> purpose = "Ordered message exchanges between participants in a scenario.";
        attribute :>> defaultViewKind = DiagramViewKind::sequence;
    }
}
