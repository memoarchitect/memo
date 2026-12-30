package memo_viewpoints_context_views_system_context_view {
    private import ScalarValues::*;

    private import memo_viewpoints_definitions_operational::*;
    private import memo_core_enumerations_core::*;
    private import memo_viewpoints_context_context_viewpoint::*;

    private import memo_core_elements::*;

    // Projects supply the subject and expose the participants of their own boundary.
    view def SystemContextView :> MemoContextView {
        @MemoIdentity { :>> providedId = "VIEW-CTX-001"; :>> label = "System context"; }
        attribute :>> outputKind = (ViewOutputKind::diagram);
        attribute :>> autoPopulate = false;
        part :>> selectionQuery {
            @MemoIdentity { :>> providedId = "QRY-CTX-001"; :>> label = "System context query"; }
            attribute :>> includeRelationshipKinds = ("InteractsInContext");
        }
        ref :>> viewpointDefinition = contextViewpoint;
    }
}
