package memo_examples_manual_surgical_instrument_viewpoints_logical_views_manual_surgical_instrument_overview {
    private import memo::*;
    private import memo_examples_manual_surgical_instrument::*;
    view manualSurgicalInstrumentOverview : MemoBlockDefinitionView { expose memo_examples_manual_surgical_instrument::*; attribute depth = 2; ref :>> subjectElement = manualSurgicalInstrument; ref :>> viewpointDefinition = logicalArchitectureViewpoint; }
}
