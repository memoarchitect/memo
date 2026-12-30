package memo_viewpoints_risk_risk_viewpoint {
    private import ScalarValues::*;

    private import memo_viewpoints_definitions_diagrams::*;
    private import memo_core_enumerations_core::*;
    private import memo_viewpoints_stakeholders_concerns::*;

    private import memo_core_elements::*;

    viewpoint riskViewpoint : MemoViewpoint {
        @MemoIdentity { :>> providedId = "VP-RISK"; :>> label = "Risk views"; }
        doc /* Default viewpoint derived from the risk layer for ISO 14971-style reasoning across hazard, hazardous situation, harm, control, and verification evidence. */
        @MemoIdentity { :>> shortDescription = "Shows hazards, risks, controls, and assurance links."; }
        attribute :>> purpose = "Communicate safety risk chains and controls.";
        ref :>> memoStakeholders = (safetyEngineer);
        attribute :>> stage = WorkflowStageKind::risk;
        attribute :>> abstractionLevel = "analysis";
        attribute :>> outputKind = (ViewOutputKind::table);
        attribute :>> presentationKind = (PresentationKind::riskTable);
        ref :>> framedConcerns = (safetyConcern, regulatoryConcern);
        attribute :>> explorerLane = "assurance";
        attribute :>> explorerOrder = 2;
        attribute :>> userExtensible = true;
    }
}
