// Which workspace the far end of each relation of this package belongs to.
// The table and its three directions are explained in memo_core_relationships_workspace_membership (core).
package memo_core_relationships_workspace_membership_operational {
    private import memo_core_common::*;
    private import memo_core_enumerations_core::*;
    private import memo_core_relationships_workspace_membership::*;

    // Neither: an instrument is shared by the steps that use it, and says nothing about where they are placed.
    part membershipUses : WorkspaceMembershipEntry { attribute :>> relation = "uses"; attribute :>> direction = WorkspaceMembershipKind::neither; }
    // Neither: what a step acts on, the patient's anatomy included, is shared by the steps that act on it.
    part membershipActsOn : WorkspaceMembershipEntry { attribute :>> relation = "actsOn"; attribute :>> direction = WorkspaceMembershipKind::neither; }
    // A difficulty assessment follows its task.
    part membershipAssessesDifficulty : WorkspaceMembershipEntry { attribute :>> relation = "assessesDifficulty"; attribute :>> direction = WorkspaceMembershipKind::sourceFollowsTarget; }
    // Neither: a governing rule or standard applies to many elements and is placed by none.
    part membershipGoverns : WorkspaceMembershipEntry { attribute :>> relation = "governs"; attribute :>> direction = WorkspaceMembershipKind::neither; }
    // A context participant follows the system of interest.
    part membershipInteractsInContext : WorkspaceMembershipEntry { attribute :>> relation = "interactsInContext"; attribute :>> direction = WorkspaceMembershipKind::sourceFollowsTarget; }
    // A use context follows its subject element.
    part membershipAppliesInContext : WorkspaceMembershipEntry { attribute :>> relation = "appliesInContext"; attribute :>> direction = WorkspaceMembershipKind::sourceFollowsTarget; }
    // Neither: an environment is shared by the contexts situated in it.
    part membershipSituatedIn : WorkspaceMembershipEntry { attribute :>> relation = "situatedIn"; attribute :>> direction = WorkspaceMembershipKind::neither; }
    // Neither: an intended use and its capability are operational, not any system.
    part membershipRequiresCapability : WorkspaceMembershipEntry { attribute :>> relation = "requiresCapability"; attribute :>> direction = WorkspaceMembershipKind::neither; }
    // A capability follows the use case it enables.
    part membershipEnablesUseCase : WorkspaceMembershipEntry { attribute :>> relation = "enablesUseCase"; attribute :>> direction = WorkspaceMembershipKind::sourceFollowsTarget; }
    // A workflow follows the use case it realizes.
    part membershipRealizesUseCase : WorkspaceMembershipEntry { attribute :>> relation = "realizesUseCase"; attribute :>> direction = WorkspaceMembershipKind::sourceFollowsTarget; }
    // Neither: a capability may be realized by several systems without changing workspace ownership.
    part membershipRealizesCapability : WorkspaceMembershipEntry { attribute :>> relation = "realizesCapability"; attribute :>> direction = WorkspaceMembershipKind::neither; }
    // A need follows the use case it motivates.
    part membershipMotivates : WorkspaceMembershipEntry { attribute :>> relation = "motivates"; attribute :>> direction = WorkspaceMembershipKind::sourceFollowsTarget; }
}
