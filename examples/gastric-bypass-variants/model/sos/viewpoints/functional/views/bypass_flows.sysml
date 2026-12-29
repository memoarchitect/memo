// Our robot's functional workflow: the functions it performs, in order. Functions are inside the
// system, so this view belongs to the functional viewpoint, not the operational one.
package memo_examples_gastric_bypass_variants_viewpoints_functional_views {
    private import memo::*;
    private import ScalarValues::*;


    view bypassFlowFunctional : MemoFunctionalFlowView {
        @MemoIdentity { :>> label = "Functional workflow: our robot"; }
        expose memo_examples_gastric_bypass_variants::fcOurRobotProcedure::**;
        attribute depth = 2;
        ref :>> viewpointDefinition = functionalViewpoint;
    }
}
