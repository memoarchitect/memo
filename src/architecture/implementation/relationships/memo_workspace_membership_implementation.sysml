// Which workspace the far end of each relation of this package belongs to.
// The table and its three directions are explained in memo_core_relationships_workspace_membership (core).
package memo_core_relationships_workspace_membership_implementation {
    private import memo_core_elements::*;
    private import memo_core_enumerations_core::*;
    private import memo_core_relationships_workspace_membership::*;

    // A SOUP item follows the component that depends on it.
    part membershipDependsOnSoup : WorkspaceMembershipEntry { attribute :>> relation = "dependsOnSoup"; attribute :>> direction = WorkspaceMembershipKind::targetFollowsSource; }
    // A screen capture follows its screen.
    part membershipCapturesScreen : WorkspaceMembershipEntry { attribute :>> relation = "capturesScreen"; attribute :>> direction = WorkspaceMembershipKind::sourceFollowsTarget; }
    // A UI action follows the element that triggers it.
    part membershipElementTriggersAction : WorkspaceMembershipEntry { attribute :>> relation = "elementTriggersAction"; attribute :>> direction = WorkspaceMembershipKind::targetFollowsSource; }
    // An interaction flow follows the use case it serves.
    part membershipFlowServesUseCase : WorkspaceMembershipEntry { attribute :>> relation = "flowServesUseCase"; attribute :>> direction = WorkspaceMembershipKind::sourceFollowsTarget; }
    // Neither: navigation joins two screens; the screen it opens is not placed by the element that opens it.
    part membershipNavigatesTo : WorkspaceMembershipEntry { attribute :>> relation = "navigatesTo"; attribute :>> direction = WorkspaceMembershipKind::neither; }
    // An API call follows the SOUP version it calls, and the version follows its item (releaseOf).
    part membershipCallsVersion : WorkspaceMembershipEntry { attribute :>> relation = "callsVersion"; attribute :>> direction = WorkspaceMembershipKind::sourceFollowsTarget; }
}
