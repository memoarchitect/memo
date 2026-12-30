// Which workspace the far end of each relation of this package belongs to.
// The table and its three directions are explained in memo_core_relationships_workspace_membership (core).
package memo_core_relationships_workspace_membership_logical {
    private import memo_core_elements::*;
    private import memo_core_enumerations_core::*;
    private import memo_core_relationships_workspace_membership::*;

    // Neither: a connector joins peer components.
    part membershipLogicalConnector : WorkspaceMembershipEntry { attribute :>> relation = "logicalConnector"; attribute :>> direction = WorkspaceMembershipKind::neither; }
    // Neither: independence is a claim about two channels, not a placement.
    part membershipIndependentOf : WorkspaceMembershipEntry { attribute :>> relation = "independentOf"; attribute :>> direction = WorkspaceMembershipKind::neither; }
    // A logical architectural Layer follows the components placed in it.
    part membershipInLayer : WorkspaceMembershipEntry { attribute :>> relation = "inLayer"; attribute :>> direction = WorkspaceMembershipKind::targetFollowsSource; }
    // Neither: allowed-to-use is a layering contract between peer layers.
    part membershipAllowedToUse : WorkspaceMembershipEntry { attribute :>> relation = "allowedToUse"; attribute :>> direction = WorkspaceMembershipKind::neither; }
    part membershipInvokesFunction : WorkspaceMembershipEntry { attribute :>> relation = "invokesFunction"; attribute :>> direction = WorkspaceMembershipKind::sourceFollowsTarget; }
    // Neither: grouping components into a ComponentContainer does not change their parent-child workspace ownership.
    part membershipGroupedIn : WorkspaceMembershipEntry { attribute :>> relation = "groupedIn"; attribute :>> direction = WorkspaceMembershipKind::neither; }
}
