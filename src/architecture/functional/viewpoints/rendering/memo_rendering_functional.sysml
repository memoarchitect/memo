package memo_viewpoints_rendering_functional {
    private import ScalarValues::*;
    private import memo_core_elements::*;
    private import memo_viewpoints_definitions_layout::MemoLayoutLineStyle;
    private import memo_viewpoints_rendering_diagrams::*;

    part layerBehavioralRendering : LayerRendering {
        @MemoIdentity { :>> providedId = "LAYER-BEHAVIORAL"; :>> label = "BehavioralLayerRendering"; }
        attribute :>> layerId = "behavioral";
        attribute :>> layerLabel = "Behavioral";
        attribute :>> layerColor = "#1565C0";
    }

    part layerFunctionalRendering : LayerRendering {
        @MemoIdentity { :>> providedId = "LAYER-FUNCTIONAL"; :>> label = "FunctionalLayerRendering"; }
        attribute :>> layerId = "functional";
        attribute :>> layerLabel = "Functional";
        attribute :>> layerColor = "#1E72CE";
    }
    // Functional
    part kindMemoFunctionRendering : KindRendering { :>> kindName = "MemoFunction"; :>> kindColor = "#1E72CE"; }
    part kindFunctionalScenarioRendering : KindRendering { :>> kindName = "FunctionalScenario"; :>> kindColor = "#1E72CE"; }
    part kindFunctionalStepRendering : KindRendering { :>> kindName = "FunctionalStep"; :>> kindColor = "#1E72CE"; }
    part kindFunctionalFlowRendering : KindRendering { :>> kindName = "FunctionalFlow"; :>> kindColor = "#1E72CE"; }
    part kindFunctionalExchangeRendering : KindRendering { :>> kindName = "FunctionalExchange"; :>> kindColor = "#1E72CE"; }
    // A component function is a function one component owns: a deeper shade of the functional colour, so a reader
    // tells it from a system function at a glance in every list and diagram.
    part kindComponentFunctionRendering : KindRendering { :>> kindName = "ComponentFunction"; :>> kindColor = "#0D54A8"; }
}
