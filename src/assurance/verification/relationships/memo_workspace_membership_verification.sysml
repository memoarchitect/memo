// Which workspace the far end of each relation of this package belongs to.
// The table and its three directions are explained in memo_core_relationships_workspace_membership (core).
package memo_core_relationships_workspace_membership_verification {
    private import memo_core_elements::*;
    private import memo_core_enumerations_core::*;
    private import memo_core_relationships_workspace_membership::*;

    // A test step follows its verification case.
    part membershipPerformsStep : WorkspaceMembershipEntry { attribute :>> relation = "performsStep"; attribute :>> direction = WorkspaceMembershipKind::targetFollowsSource; }
    // A test element follows the function it exercises.
    part membershipExercisesFunction : WorkspaceMembershipEntry { attribute :>> relation = "exercisesFunction"; attribute :>> direction = WorkspaceMembershipKind::sourceFollowsTarget; }
}
