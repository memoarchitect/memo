package memo_rules_closure_realization {
    private import ScalarValues::*;
    private import memo_core_consistency_rules::*;
    private import memo_core_enumerations_core::*;
    private import memo_core_elements::*;
    private import memo_artifacts_standards_traceability::EnforcesClause;
    private import memo_artifacts_standards_fda_cybersecurity::*;
    private import memo_artifacts_standards_iec_62304::*;
    private import memo_artifacts_standards_iec_62366_1::*;
    private import memo_artifacts_standards_iso_13485::*;
    private import memo_artifacts_standards_iso_14971::*;

    // Judged on a released or approved record only, as CR-ONT-088 is: a draft release is allowed to be unfinished.
    constraint def ReleaseContainsSoupRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-MED-114"; }
        attribute tailoring = RuleTailoringKind::assurance;
        attribute domain = RuleDomainKind::medicalDevice;
        attribute obligation = RuleObligationKind::required;
        attribute appliesTo = "ReleaseRecord";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "A release of a system identifies every SOUP item its software depends on at a version, so it contains a version of each SOUP item that the system, anything it is composed of, or the software that realizes either, depends on. A version of a SOUP item is a version of each component nested in it.";
        attribute predicateExpression = "not(attributes.status == 'ElementStatusKind::approved' or attributes.status == 'ElementStatusKind::released') or downstream(releaseOf)->forAll(downstream(dependsOnSoup)->forAll((upstream(releaseOf)->exists(upstream(contains)->exists(id == subject.id)) or upstream(composes)->exists(upstream(releaseOf)->exists(upstream(contains)->exists(id == subject.id))))) and downstream(composes)->forAll(downstream(dependsOnSoup)->forAll((upstream(releaseOf)->exists(upstream(contains)->exists(id == subject.id)) or upstream(composes)->exists(upstream(releaseOf)->exists(upstream(contains)->exists(id == subject.id)))))) and downstream(realizedBy)->forAll(downstream(dependsOnSoup)->forAll((upstream(releaseOf)->exists(upstream(contains)->exists(id == subject.id)) or upstream(composes)->exists(upstream(releaseOf)->exists(upstream(contains)->exists(id == subject.id))))) and downstream(composes)->forAll(downstream(dependsOnSoup)->forAll((upstream(releaseOf)->exists(upstream(contains)->exists(id == subject.id)) or upstream(composes)->exists(upstream(releaseOf)->exists(upstream(contains)->exists(id == subject.id))))))) and downstream(composes)->forAll(downstream(realizedBy)->forAll(downstream(dependsOnSoup)->forAll((upstream(releaseOf)->exists(upstream(contains)->exists(id == subject.id)) or upstream(composes)->exists(upstream(releaseOf)->exists(upstream(contains)->exists(id == subject.id))))) and downstream(composes)->forAll(downstream(dependsOnSoup)->forAll((upstream(releaseOf)->exists(upstream(contains)->exists(id == subject.id)) or upstream(composes)->exists(upstream(releaseOf)->exists(upstream(contains)->exists(id == subject.id)))))))) and typedUsages->forAll(downstream(dependsOnSoup)->forAll((upstream(releaseOf)->exists(upstream(contains)->exists(id == subject.id)) or upstream(composes)->exists(upstream(releaseOf)->exists(upstream(contains)->exists(id == subject.id))))) and downstream(composes)->forAll(downstream(dependsOnSoup)->forAll((upstream(releaseOf)->exists(upstream(contains)->exists(id == subject.id)) or upstream(composes)->exists(upstream(releaseOf)->exists(upstream(contains)->exists(id == subject.id)))))) and downstream(realizedBy)->forAll(downstream(dependsOnSoup)->forAll((upstream(releaseOf)->exists(upstream(contains)->exists(id == subject.id)) or upstream(composes)->exists(upstream(releaseOf)->exists(upstream(contains)->exists(id == subject.id))))) and downstream(composes)->forAll(downstream(dependsOnSoup)->forAll((upstream(releaseOf)->exists(upstream(contains)->exists(id == subject.id)) or upstream(composes)->exists(upstream(releaseOf)->exists(upstream(contains)->exists(id == subject.id))))))) and downstream(composes)->forAll(downstream(realizedBy)->forAll(downstream(dependsOnSoup)->forAll((upstream(releaseOf)->exists(upstream(contains)->exists(id == subject.id)) or upstream(composes)->exists(upstream(releaseOf)->exists(upstream(contains)->exists(id == subject.id))))) and downstream(composes)->forAll(downstream(dependsOnSoup)->forAll((upstream(releaseOf)->exists(upstream(contains)->exists(id == subject.id)) or upstream(composes)->exists(upstream(releaseOf)->exists(upstream(contains)->exists(id == subject.id))))))))))";
        constraint { true }
    }
    #EnforcesClause dependency from ReleaseContainsSoupRule to iec62304::iec62304Clause8::iec62304Clause8_1::iec62304Clause8_1_2;
}
