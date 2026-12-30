// Which workspace the far end of each relation of this package belongs to.
// The table and its three directions are explained in memo_core_relationships_workspace_membership (core).
package memo_core_relationships_workspace_membership_requirements {
    private import memo_core_elements::*;
    private import memo_core_enumerations_core::*;
    private import memo_core_relationships_workspace_membership::*;

    // Neither: a need of the care team arises in work that several systems share.
    part membershipArisesIn : WorkspaceMembershipEntry { attribute :>> relation = "arisesIn"; attribute :>> direction = WorkspaceMembershipKind::neither; }
    // Neither: a need and its holder are each placed on their own.
    part membershipHeldBy : WorkspaceMembershipEntry { attribute :>> relation = "heldBy"; attribute :>> direction = WorkspaceMembershipKind::neither; }

    // A need follows the use case it motivates.
    part membershipMotivates : WorkspaceMembershipEntry { attribute :>> relation = "motivates"; attribute :>> direction = WorkspaceMembershipKind::sourceFollowsTarget; }
}
