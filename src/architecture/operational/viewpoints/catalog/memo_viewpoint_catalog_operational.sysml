package memo_viewpoints_catalog_operational {
    private import ScalarValues::*;
    private import memo_core_elements::*;
    private import memo_core_enumerations_core::*;
    private import memo_viewpoints_definitions_diagrams::*;

    viewpoint vpSystemContext : MemoViewpoint {
        @MemoIdentity { :>> providedId = "VP-CAT-002"; :>> label = "System context"; }
        attribute :>> purpose = "System of interest, actors, external systems, and context exchanges.";
        attribute :>> defaultViewKind = DiagramViewKind::general;
    }
    // ── Operational world ───────────────────────────────────────
    viewpoint vpUseCase : MemoViewpoint {
        @MemoIdentity { :>> providedId = "VP-CAT-003"; :>> label = "Use case"; }
        attribute :>> purpose = "Use cases, initiating users, supporting actors, and motivating needs.";
        attribute :>> defaultViewKind = DiagramViewKind::general;
    }
    viewpoint vpOperationalWorkflow : MemoViewpoint {
        @MemoIdentity { :>> label = "Operational workflow"; }
        attribute :>> purpose = "Workflow steps, decisions, parallel work, handoffs, and roles of the work done with a system.";
        attribute :>> defaultViewKind = DiagramViewKind::actionflow;
    }

    viewpoint vpScenario : MemoViewpoint {
        @MemoIdentity { :>> providedId = "VP-CAT-005"; :>> label = "Scenario"; }
        attribute :>> purpose = "Selected paths through workflows: variants, conditions, variation points.";
        attribute :>> defaultViewKind = DiagramViewKind::actionflow;
    }
}
