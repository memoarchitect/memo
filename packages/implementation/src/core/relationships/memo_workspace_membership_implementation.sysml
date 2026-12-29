// Which workspace the far end of each relation of this package belongs to.
// The table and its three directions are explained in memo_core_relationships_workspace_membership (core).
package memo_core_relationships_workspace_membership_implementation {
    private import memo_core_common::*;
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
    // Neither: an interface revision belongs to the system of systems, and the systems that implement it are peers.
    part membershipImplements : WorkspaceMembershipEntry { attribute :>> relation = "implements"; attribute :>> direction = WorkspaceMembershipKind::neither; }
    // A project follows the releases it feeds, as a device follows what it covers: a project that feeds releases
    // of two systems is shared, and one that feeds none is Unassigned (work that reached nothing).
    part membershipFeeds : WorkspaceMembershipEntry { attribute :>> relation = "feeds"; attribute :>> direction = WorkspaceMembershipKind::sourceFollowsTarget; }
    // Neither: a variant is placed by its variation point; the project that introduced it is not drawn into it.
    part membershipIntroducedBy : WorkspaceMembershipEntry { attribute :>> relation = "introducedBy"; attribute :>> direction = WorkspaceMembershipKind::neither; }
    // A use error follows the element it occurs at.
    part membershipErrorAtElement : WorkspaceMembershipEntry { attribute :>> relation = "errorAtElement"; attribute :>> direction = WorkspaceMembershipKind::sourceFollowsTarget; }
    // A risk control follows the element that implements it.
    part membershipControlImplementedBy : WorkspaceMembershipEntry { attribute :>> relation = "controlImplementedBy"; attribute :>> direction = WorkspaceMembershipKind::sourceFollowsTarget; }
}
