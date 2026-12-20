package memo_examples_surgical_closure_workflow_viewpoints_logical_views_surgical_closure_workflow_overview {
    private import memo::*;
    private import memo_examples_surgical_closure_workflow::*;

    view surgicalClosureWorkflowOverview : MemoOperationalFlowView {
        expose memo_examples_surgical_closure_workflow::*;
        attribute depth = 2;
        ref :>> viewpointDefinition = logicalArchitectureViewpoint;
    }
}
