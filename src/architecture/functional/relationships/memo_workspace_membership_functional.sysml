// Which workspace the far end of each relation of this package belongs to.
// The table and its three directions are explained in memo_core_relationships_workspace_membership (core).
package memo_core_relationships_workspace_membership_functional {
    private import memo_core_elements::*;
    private import memo_core_enumerations_core::*;
    private import memo_core_relationships_workspace_membership::*;

    // The distinguished functional root belongs to its system; its owned actions follow by native composition.
    part membershipFunctionalRoot : WorkspaceMembershipEntry { attribute :>> relation = "functionalRoot"; attribute :>> direction = WorkspaceMembershipKind::targetFollowsSource; }
}
