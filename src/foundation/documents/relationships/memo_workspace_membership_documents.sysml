// Which workspace the far end of each relation of this package belongs to.
// The table and its three directions are explained in memo_core_relationships_workspace_membership (core).
package memo_core_relationships_workspace_membership_documents {
    private import memo_core_elements::*;
    private import memo_core_enumerations_core::*;
    private import memo_core_relationships_workspace_membership::*;

    // Neither: a clause belongs to the standards library, not to any workspace.
    part membershipConformsTo : WorkspaceMembershipEntry { attribute :>> relation = "conformsTo"; attribute :>> direction = WorkspaceMembershipKind::neither; }
    // A controlled document follows the elements that trace to it.
    part membershipTracesToDocument : WorkspaceMembershipEntry { attribute :>> relation = "tracesToDocument"; attribute :>> direction = WorkspaceMembershipKind::targetFollowsSource; }
    // A document is expected by the systems whose design history lists it, and its revisions follow it (releaseOf).
    part membershipInDesignHistoryOf : WorkspaceMembershipEntry { attribute :>> relation = "inDesignHistoryOf"; attribute :>> direction = WorkspaceMembershipKind::sourceFollowsTarget; }
}
