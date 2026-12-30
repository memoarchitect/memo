// Which workspace the far end of each relation of this package belongs to.
// The table and its three directions are explained in memo_core_relationships_workspace_membership (core).
package memo_core_relationships_workspace_membership_risk {
    private import memo_core_elements::*;
    private import memo_core_enumerations_core::*;
    private import memo_core_relationships_workspace_membership::*;

    // Neither: a benefit and the risk it is weighed against are each placed on their own.
    part membershipWeighedAgainst : WorkspaceMembershipEntry { attribute :>> relation = "weighedAgainst"; attribute :>> direction = WorkspaceMembershipKind::neither; }
    // An effect follows its cause.
    part membershipCauses : WorkspaceMembershipEntry { attribute :>> relation = "causes"; attribute :>> direction = WorkspaceMembershipKind::targetFollowsSource; }
    // A detection method follows the failure mode it detects.
    part membershipDetectedBy : WorkspaceMembershipEntry { attribute :>> relation = "detectedBy"; attribute :>> direction = WorkspaceMembershipKind::targetFollowsSource; }
    // Neither: fault-tree nodes are joined, not placed, by their gates.
    part membershipInputToGate : WorkspaceMembershipEntry { attribute :>> relation = "inputToGate"; attribute :>> direction = WorkspaceMembershipKind::neither; }
    // Neither: fault-tree nodes are joined, not placed, by their gates.
    part membershipProducesEvent : WorkspaceMembershipEntry { attribute :>> relation = "producesEvent"; attribute :>> direction = WorkspaceMembershipKind::neither; }
    // Neither: a cut set names events that are placed on their own.
    part membershipContainsEvent : WorkspaceMembershipEntry { attribute :>> relation = "containsEvent"; attribute :>> direction = WorkspaceMembershipKind::neither; }
    // A hazard follows the HAZOP deviation that identifies it.
    part membershipIdentifiesHazard : WorkspaceMembershipEntry { attribute :>> relation = "identifiesHazard"; attribute :>> direction = WorkspaceMembershipKind::targetFollowsSource; }
    // A failure mode follows its element.
    part membershipHasFailureMode : WorkspaceMembershipEntry { attribute :>> relation = "hasFailureMode"; attribute :>> direction = WorkspaceMembershipKind::targetFollowsSource; }
    // Neither: a trace between risk elements places neither. Both ends are risk items (`TracesRisk` joins
    // RiskItem to RiskItem), so the relation names no design element to anchor to; a risk item belongs to the
    // system through the relation that ties it to one (a failure mode, a control measure's allocation).
    // Decided 2026-10-14: a risk chain with no such tie is Unassigned, which is the finding, not a gap here.
    part membershipTracesRisk : WorkspaceMembershipEntry { attribute :>> relation = "tracesRisk"; attribute :>> direction = WorkspaceMembershipKind::neither; }
    // A harm follows the hazardous situation that leads to it.
    part membershipLeadsToHarm : WorkspaceMembershipEntry { attribute :>> relation = "leadsToHarm"; attribute :>> direction = WorkspaceMembershipKind::targetFollowsSource; }
    // A hazard or hazardous situation follows the activity, scenario or workflow in which it arises
    // (transitively reaching the system that performs or owns that activity/function).
    part membershipHazardArisesIn : WorkspaceMembershipEntry { attribute :>> relation = "hazardArisesIn"; attribute :>> direction = WorkspaceMembershipKind::sourceFollowsTarget; }
    // Neither: a risk matrix is shared by every risk assessed against it.
    part membershipAssessedAgainst : WorkspaceMembershipEntry { attribute :>> relation = "assessedAgainst"; attribute :>> direction = WorkspaceMembershipKind::neither; }
    // A risk estimate follows the risk element it is for.
    part membershipEstimatedFor : WorkspaceMembershipEntry { attribute :>> relation = "estimatedFor"; attribute :>> direction = WorkspaceMembershipKind::sourceFollowsTarget; }
    // Neither: a residual risk and its control are each placed already.
    part membershipReducedBy : WorkspaceMembershipEntry { attribute :>> relation = "reducedBy"; attribute :>> direction = WorkspaceMembershipKind::neither; }
    // Neither: an overall residual-risk evaluation spans the whole device.
    part membershipEvaluatedIn : WorkspaceMembershipEntry { attribute :>> relation = "evaluatedIn"; attribute :>> direction = WorkspaceMembershipKind::neither; }
    // A risk control follows the risk it mitigates.
    part membershipMitigates : WorkspaceMembershipEntry { attribute :>> relation = "mitigates"; attribute :>> direction = WorkspaceMembershipKind::sourceFollowsTarget; }
    // A surveillance finding follows the design element it feeds back to.
    part membershipFeedsBackTo : WorkspaceMembershipEntry { attribute :>> relation = "feedsBackTo"; attribute :>> direction = WorkspaceMembershipKind::sourceFollowsTarget; }
    // Neither: the relations of the extended risk analysis have never placed an element in a workspace.
    part membershipRiskAnalysisCorrespondsToHarm : WorkspaceMembershipEntry { attribute :>> relation = "riskAnalysisCorrespondsToHarm"; attribute :>> direction = WorkspaceMembershipKind::neither; }
    part membershipRiskAnalysisIntroducesRisk : WorkspaceMembershipEntry { attribute :>> relation = "riskAnalysisIntroducesRisk"; attribute :>> direction = WorkspaceMembershipKind::neither; }
    part membershipRiskAnalysisMapsAdverseEvent : WorkspaceMembershipEntry { attribute :>> relation = "riskAnalysisMapsAdverseEvent"; attribute :>> direction = WorkspaceMembershipKind::neither; }

    // A risk control follows the element that implements it.
    part membershipControlImplementedBy : WorkspaceMembershipEntry { attribute :>> relation = "controlImplementedBy"; attribute :>> direction = WorkspaceMembershipKind::sourceFollowsTarget; }
}
