package memo_viewpoints_rendering_requirements {
    private import ScalarValues::*;
    private import memo_core_elements::*;
    private import memo_viewpoints_definitions_layout::MemoLayoutLineStyle;
    private import memo_viewpoints_rendering_diagrams::*;

    part layerRequirementsRendering : LayerRendering {
        @MemoIdentity { :>> providedId = "LAYER-REQUIREMENTS"; :>> label = "RequirementsLayerRendering"; }
        attribute :>> layerId = "requirements";
        attribute :>> layerLabel = "Requirements";
        attribute :>> layerColor = "#E54D1F";
    }
    part kindSystemConstantRendering : KindRendering { :>> kindName = "SystemConstant"; :>> kindColor = "#DA420F"; }
    part kindNotificationSpecRendering : KindRendering { :>> kindName = "NotificationSpec"; :>> kindColor = "#DA420F"; }
}
