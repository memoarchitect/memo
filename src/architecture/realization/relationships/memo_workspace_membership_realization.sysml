// Which workspace the far end of each relation of this package belongs to.
// The table and its three directions are explained in memo_core_relationships_workspace_membership (core).
package memo_core_relationships_workspace_membership_realization {
    private import memo_core_elements::*;
    private import memo_core_enumerations_core::*;
    private import memo_core_relationships_workspace_membership::*;

    // A module follows the deployment unit it is packaged in.
    part membershipPackagedIn : WorkspaceMembershipEntry { attribute :>> relation = "packagedIn"; attribute :>> direction = WorkspaceMembershipKind::sourceFollowsTarget; }
    // The hardware or software follows the logical component it realizes: the logical component is
    // what a System contains, and what implements it belongs to the same System (logical and
    // implementation are separate structures joined by this allocation, never nested).
    part membershipRealizedBy : WorkspaceMembershipEntry { attribute :>> relation = "realizedBy"; attribute :>> direction = WorkspaceMembershipKind::targetFollowsSource; }
    // A deployment unit follows the node it is deployed on.
    part membershipDeployedOn : WorkspaceMembershipEntry { attribute :>> relation = "deployedOn"; attribute :>> direction = WorkspaceMembershipKind::sourceFollowsTarget; }
    // A runtime component or environment follows the environment or node it runs on.
    part membershipRunsOn : WorkspaceMembershipEntry { attribute :>> relation = "runsOn"; attribute :>> direction = WorkspaceMembershipKind::sourceFollowsTarget; }
    // A memory device follows the component bound to it.
    part membershipMemoryBinding : WorkspaceMembershipEntry { attribute :>> relation = "memoryBinding"; attribute :>> direction = WorkspaceMembershipKind::targetFollowsSource; }
    // A physical medium follows the exchange bound to it.
    part membershipConnectionBinding : WorkspaceMembershipEntry { attribute :>> relation = "connectionBinding"; attribute :>> direction = WorkspaceMembershipKind::targetFollowsSource; }
    // A flow specification follows the end-to-end flow it belongs to.
    part membershipFlowComprisesSpec : WorkspaceMembershipEntry { attribute :>> relation = "flowComprisesSpec"; attribute :>> direction = WorkspaceMembershipKind::targetFollowsSource; }
    // Neither: an end-to-end flow crosses deployment units; it is not part of any one.
    part membershipFlowTraversesBinding : WorkspaceMembershipEntry { attribute :>> relation = "flowTraversesBinding"; attribute :>> direction = WorkspaceMembershipKind::neither; }
}
