package memo_viewpoints_clinical_workflow_clinical_workflow_viewpoint {
    private import ScalarValues::*;

    private import memo_viewpoints_definitions_diagrams::*;
    private import memo_core_enumerations_core::*;
    private import memo_viewpoints_stakeholders_concerns::*;

    private import memo_core_elements::*;

    viewpoint clinicalWorkflowViewpoint : MemoViewpoint {
        @MemoIdentity { :>> providedId = "VP-CLINWF"; :>> label = "ClinicalWorkflowViewpoint"; }
        doc /* Clinical Procedures, level 1 of the operational levels: the clinical use cases, their workflows and scenarios, and the steps the care team performs. It names no product; the operational workflows that realize it are the Operational viewpoint's. Not the Clinical viewpoint, which presents clinical evidence. */
        @MemoIdentity { :>> shortDescription = "Shows the clinical procedures, their use cases, workflows and scenarios: what must happen to the patient, with no product."; }
        attribute :>> purpose = "Communicate the clinical baseline every system variant is compared against.";
        ref :>> memoStakeholders = (clinicalEngineer, systemArchitect);
        attribute :>> stage = WorkflowStageKind::context;
        attribute :>> abstractionLevel = "clinical";
        attribute :>> outputKind = (ViewOutputKind::diagram);
        attribute :>> presentationKind = (PresentationKind::activityDiagram);
        ref :>> framedConcerns = (safetyConcern, clinicalConcern);
        attribute :>> explorerLane = "architecture";
        attribute :>> explorerOrder = 0;
        attribute :>> userExtensible = true;
    }
}
