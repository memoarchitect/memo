package memo_viewpoints_rendering_verification {
    private import ScalarValues::*;
    private import memo_core_elements::*;
    private import memo_viewpoints_definitions_layout::MemoLayoutLineStyle;
    private import memo_viewpoints_rendering_diagrams::*;

    part layerVerificationRendering : LayerRendering {
        @MemoIdentity { :>> providedId = "LAYER-VERIFICATION"; :>> label = "VerificationLayerRendering"; }
        attribute :>> layerId = "verification";
        attribute :>> layerLabel = "Verification";
        attribute :>> layerColor = "#D47B0C";
    }

    part layerVerificationValidationRendering : LayerRendering {
        @MemoIdentity { :>> providedId = "LAYER-VERIFICATION-VALIDATION"; :>> label = "VerificationValidationLayerRendering"; }
        attribute :>> layerId = "verification-validation";
        attribute :>> layerLabel = "Verification Validation";
        attribute :>> layerColor = "#D47B0C";
    }
    part kindTestWorkflowRendering : KindRendering { :>> kindName = "TestWorkflow"; :>> kindColor = "#B45309"; }
    part kindTestScenarioRendering : KindRendering { :>> kindName = "TestScenario"; :>> kindColor = "#D97706"; }
    part kindTestStepRendering : KindRendering { :>> kindName = "TestStep"; :>> kindColor = "#C87307"; }
}
