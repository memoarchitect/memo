package memo_viewpoints_functional_functional_viewpoint {
    private import ScalarValues::*;

    private import memo_viewpoints_definitions_diagrams::*;
    private import memo_core_enumerations_core::*;
    private import memo_viewpoints_stakeholders_concerns::*;

    private import memo_core_elements::*;

    viewpoint functionalViewpoint : MemoViewpoint {
        @MemoIdentity { :>> providedId = "VP-FUNC"; :>> label = "Functional views"; }
        doc /* Default viewpoint derived from the functions layer for what the system does, independent of how it is structured — function trees, function allocation, and behavior triggers. */
        @MemoIdentity { :>> shortDescription = "Shows system functions, their decomposition, and allocation."; }
        attribute :>> purpose = "Describe the system's functional decomposition and behavior.";
        ref :>> memoStakeholders = (systemArchitect);
        attribute :>> stage = WorkflowStageKind::architecture;
        attribute :>> abstractionLevel = "functional";
        attribute :>> outputKind = (ViewOutputKind::diagram);
        attribute :>> presentationKind = (PresentationKind::activityDiagram);
        ref :>> framedConcerns = (safetyConcern, performanceConcern);
        attribute :>> explorerLane = "architecture";
        attribute :>> explorerOrder = 2;
        attribute :>> userExtensible = true;
    }
}
