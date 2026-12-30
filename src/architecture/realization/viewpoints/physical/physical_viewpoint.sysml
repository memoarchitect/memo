package memo_viewpoints_physical_physical_viewpoint {
    private import ScalarValues::*;

    private import memo_viewpoints_definitions_diagrams::*;
    private import memo_core_enumerations_core::*;
    private import memo_viewpoints_stakeholders_concerns::*;

    private import memo_core_elements::*;

    viewpoint physicalViewpoint : MemoViewpoint {
        @MemoIdentity { :>> providedId = "VP-PHY"; :>> label = "Physical views"; }
        doc /* Default viewpoint derived from the physical and hardware structure layers for bill-of-materials, hardware decomposition, physical interfaces, and network/connectivity topology. */
        @MemoIdentity { :>> shortDescription = "Shows physical components, hardware structure, and their interconnections."; }
        attribute :>> purpose = "Describe the system's physical realization and interconnections.";
        ref :>> memoStakeholders = (hardwareEngineer);
        attribute :>> stage = WorkflowStageKind::architecture;
        attribute :>> abstractionLevel = "physical";
        attribute :>> outputKind = (ViewOutputKind::diagram);
        attribute :>> presentationKind = (PresentationKind::blockDiagram);
        ref :>> framedConcerns = (reliabilityConcern, interoperabilityConcern);
        attribute :>> explorerLane = "architecture";
        attribute :>> explorerOrder = 5;
        attribute :>> userExtensible = true;
    }
}
