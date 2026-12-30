package memo_viewpoints_usability_usability_viewpoint {
    private import ScalarValues::*;

    private import memo_viewpoints_definitions_diagrams::*;
    private import memo_core_enumerations_core::*;
    private import memo_viewpoints_stakeholders_concerns::*;

    private import memo_core_elements::*;

    viewpoint usabilityViewpoint : MemoViewpoint {
        @MemoIdentity { :>> providedId = "VP-USE"; :>> label = "Human factors views"; }
        doc /* Default viewpoint derived from the context and requirements layers for IEC 62366-1 usability engineering — actors, use contexts, identified use errors, and requirements tagged with the usability concern. Reuses existing context-layer elements (Actor, UseContext, UseError) rather than a separate usability layer. */
        @MemoIdentity { :>> shortDescription = "Shows use contexts, actors, use errors, and usability requirements."; }
        attribute :>> purpose = "Communicate use-related hazards and usability requirements for the device.";
        ref :>> memoStakeholders = (usabilityEngineer, safetyEngineer);
        attribute :>> stage = WorkflowStageKind::requirements;
        attribute :>> abstractionLevel = "usability";
        attribute :>> outputKind = (ViewOutputKind::documentSection);
        attribute :>> presentationKind = (PresentationKind::narrativeSection);
        ref :>> framedConcerns = (usabilityConcern, safetyConcern);
        attribute :>> explorerLane = "assurance";
        attribute :>> explorerOrder = 4;
        attribute :>> userExtensible = true;
    }
}
