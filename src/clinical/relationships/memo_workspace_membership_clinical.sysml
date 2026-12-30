// Which workspace the far end of each relation of this package belongs to.
// The table and its three directions are explained in memo_core_relationships_workspace_membership (core).
package memo_core_relationships_workspace_membership_clinical {
    private import memo_core_elements::*;
    private import memo_core_enumerations_core::*;
    private import memo_core_relationships_workspace_membership::*;

    // Neither: a procedure, its workflow and what it treats name no system, so none of them is in the workspace of one.
    part membershipClinicalTreatsIndication : WorkspaceMembershipEntry { attribute :>> relation = "clinicalTreatsIndication"; attribute :>> direction = WorkspaceMembershipKind::neither; }
    part membershipClinicalTargetsAnatomy : WorkspaceMembershipEntry { attribute :>> relation = "clinicalTargetsAnatomy"; attribute :>> direction = WorkspaceMembershipKind::neither; }
    part membershipClinicalHasWorkflow : WorkspaceMembershipEntry { attribute :>> relation = "clinicalHasWorkflow"; attribute :>> direction = WorkspaceMembershipKind::neither; }
    part membershipClinicalChecksEndpoint : WorkspaceMembershipEntry { attribute :>> relation = "clinicalChecksEndpoint"; attribute :>> direction = WorkspaceMembershipKind::neither; }
    part membershipClinicalLeadsToNeed : WorkspaceMembershipEntry { attribute :>> relation = "clinicalLeadsToNeed"; attribute :>> direction = WorkspaceMembershipKind::neither; }
}
