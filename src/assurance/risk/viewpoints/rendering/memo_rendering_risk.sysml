package memo_viewpoints_rendering_risk {
    private import ScalarValues::*;
    private import memo_core_elements::*;
    private import memo_viewpoints_definitions_layout::MemoLayoutLineStyle;
    private import memo_viewpoints_rendering_diagrams::*;

    part layerSafetyRendering : LayerRendering {
        @MemoIdentity { :>> providedId = "LAYER-SAFETY"; :>> label = "SafetyLayerRendering"; }
        attribute :>> layerId = "safety";
        attribute :>> layerLabel = "Safety";
        attribute :>> layerColor = "#DC3335";
    }

    part layerSafetyRiskRendering : LayerRendering {
        @MemoIdentity { :>> providedId = "LAYER-SAFETY-RISK"; :>> label = "SafetyRiskLayerRendering"; }
        attribute :>> layerId = "safety-risk";
        attribute :>> layerLabel = "Safety Risk";
        attribute :>> layerColor = "#DC3335";
    }
    // Risk: hazards and risks in the layer's own red, analyses lighter, controls deeper
    part kindRiskItemRendering : KindRendering { :>> kindName = "RiskItem"; :>> kindColor = "#DC3335"; }
    part kindRiskRendering : KindRendering { :>> kindName = "Risk"; :>> kindColor = "#DC3335"; }
    part kindReasonablyForeseeableMisuseRendering : KindRendering { :>> kindName = "ReasonablyForeseeableMisuse"; :>> kindColor = "#DC3335"; }
    part kindSafetyRelatedCharacteristicRendering : KindRendering { :>> kindName = "SafetyRelatedCharacteristic"; :>> kindColor = "#DC3335"; }
    part kindRiskMatrixRendering : KindRendering { :>> kindName = "RiskMatrix"; :>> kindColor = "#DC3335"; }
    part kindOverallResidualRiskEvaluationRendering : KindRendering { :>> kindName = "OverallResidualRiskEvaluation"; :>> kindColor = "#DC3335"; }
    part kindBenefitRendering : KindRendering { :>> kindName = "Benefit"; :>> kindColor = "#DC3335"; }
    part kindFailureModeRendering : KindRendering { :>> kindName = "FailureMode"; :>> kindColor = "#E73F3E"; }
    part kindFailureEffectRendering : KindRendering { :>> kindName = "FailureEffect"; :>> kindColor = "#E73F3E"; }
    part kindFailureCauseRendering : KindRendering { :>> kindName = "FailureCause"; :>> kindColor = "#E73F3E"; }
    part kindFMEAWorksheetRendering : KindRendering { :>> kindName = "FMEAWorksheet"; :>> kindColor = "#E73F3E"; }
    part kindFMEAActionRendering : KindRendering { :>> kindName = "FMEAAction"; :>> kindColor = "#E73F3E"; }
    part kindFaultTreeRendering : KindRendering { :>> kindName = "FaultTree"; :>> kindColor = "#E73F3E"; }
    part kindFaultTreeNodeRendering : KindRendering { :>> kindName = "FaultTreeNode"; :>> kindColor = "#E73F3E"; }
    part kindHAZOPStudyRendering : KindRendering { :>> kindName = "HAZOPStudy"; :>> kindColor = "#E73F3E"; }
    part kindHAZOPNodeRendering : KindRendering { :>> kindName = "HAZOPNode"; :>> kindColor = "#E73F3E"; }
    part kindDetectionMethodRendering : KindRendering { :>> kindName = "DetectionMethod"; :>> kindColor = "#E73F3E"; }
    part kindRiskControlMeasureRendering : KindRendering { :>> kindName = "RiskControlMeasure"; :>> kindColor = "#D1262C"; }
}
