package memo_viewpoints_rendering_clinical {
    private import ScalarValues::*;
    private import memo_core_elements::*;
    private import memo_viewpoints_definitions_layout::MemoLayoutLineStyle;
    private import memo_viewpoints_rendering_diagrams::*;

    part kindClinicalUseCaseRendering : KindRendering { :>> kindName = "ClinicalUseCase"; :>> kindColor = "#1976D2"; }
    part kindClinicalWorkflowRendering : KindRendering { :>> kindName = "ClinicalWorkflow"; :>> kindColor = "#1976D2"; }
    part kindClinicalScenarioRendering : KindRendering { :>> kindName = "ClinicalScenario"; :>> kindColor = "#1976D2"; }
    part kindClinicalStepRendering : KindRendering { :>> kindName = "ClinicalStep"; :>> kindColor = "#1976D2"; }
}
