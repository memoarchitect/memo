package memo_examples_multidimensional_layers_viewpoints_logical_views_multidimensional_layers_overview {
    private import memo::*;
    private import memo_examples_multidimensional_layers::*;

    view multidimensionalLayersOverview : MemoBlockDefinitionView {
        expose memo_examples_multidimensional_layers::*;
        attribute depth = 2;
        ref :>> subjectElement = multidimensionalLayers; ref :>> viewpointDefinition = logicalArchitectureViewpoint;
    }
}
