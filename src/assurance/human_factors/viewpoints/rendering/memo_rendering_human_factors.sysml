package memo_viewpoints_rendering_human_factors {
    private import ScalarValues::*;
    private import memo_core_elements::*;
    private import memo_viewpoints_definitions_layout::MemoLayoutLineStyle;
    private import memo_viewpoints_rendering_diagrams::*;

    part layerHumanFactorsRendering : LayerRendering {
        @MemoIdentity { :>> providedId = "LAYER-HUMAN-FACTORS"; :>> label = "HumanFactorsLayerRendering"; }
        attribute :>> layerId = "human-factors";
        attribute :>> layerLabel = "Human Factors";
        attribute :>> layerColor = "#DF6712";
    }
    // Human factors
    part kindUseErrorRendering : KindRendering { :>> kindName = "UseError"; :>> kindColor = "#DF6712"; }
}
