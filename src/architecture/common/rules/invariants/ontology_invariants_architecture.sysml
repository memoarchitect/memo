package memo_rules_ontology_architecture {
    private import ScalarValues::*;
    private import memo_core_consistency_rules::*;
    private import memo_core_enumerations_core::*;
    private import memo_core_elements::*;
    private import memo_artifacts_standards_traceability::EnforcesClause;
    private import memo_artifacts_standards_iec_62366_1::*;
    private import memo_artifacts_standards_iso_13485::*;
    private import memo_artifacts_standards_iec_62304::*;

    // ─── Release selections ────────────────────────────────────
    //
    // A release record selects features (`#SelectsFeature`), and through them the variants that realize
    // them (`#RealizesFeature`, variant to feature). The rules read a record's selection by navigation;
    // `selectRelease` (memo-tools `model/variability.ts`) is the same join in code and a test holds the
    // two equal. `upstream` / `downstream` are transitive and directed; the bare relation name is one
    // hop in both directions, which is what the symmetric `excludesFeature` needs (a transitive reading
    // would make A and C exclusive because each excludes B).

    constraint def ReleaseSelectsProposedVariantRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-088"; }
        attribute tailoring = RuleTailoringKind::methodology;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "ReleaseRecord";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "An approved or released record contains what it selects. A feature whose variant is still proposed has no approved design behind it, so a record that has passed approval cannot select it. A record with no status, or one still being drafted, is not judged.";
        attribute predicateExpression = "not(attributes.status == 'ElementStatusKind::approved' or attributes.status == 'ElementStatusKind::released') or downstream(selectsFeature)->forAll(upstream(realizesFeature)->forAll(attributes.status != 'ElementStatusKind::proposed'))";
        constraint { true }
    }
    constraint def ReleaseSelectionConsistentRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-089"; }
        // An invariant: requires and excludes are the family's own declarations, and a selection that
        // breaks them contradicts the model, whatever the record's status.
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "ReleaseRecord";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "A record selects a set of features that satisfies the family's rules: every feature a selected feature requires is selected too, and no two selected features exclude each other.";
        attribute predicateExpression = "downstream(selectsFeature)->forAll(downstream(requiresFeature)->forAll(upstream(selectsFeature)->exists(id == subject.id)) and excludesFeature->forAll(upstream(selectsFeature)->forAll(id != subject.id)))";
        constraint { true }
    }
    // Every variation point of the item a record is a release of is resolved to ONE variant, and no
    // variation point anywhere has two. Two halves, one rule:
    //   at most one  -- any record, any status: a record that selects the features of two variants
    //                   of one point describes no product. Needs no item.
    //   exactly one  -- an approved or released record that is `#ReleaseOf` an item: each variation
    //                   point the item owns (`composes`, transitive, so an SoS record judges the
    //                   points of the SoS and each system record those of its own system; ownership
    //                   does not cross typing) has one selected variant. A draft is allowed to be
    //                   unfinished, as in CR-ONT-088.
    // Not asked of the exactly-one half: a point none of whose variants realizes a feature (a
    // release can neither select nor drop its variants, so it cannot resolve it), a point owned by
    // a variant the record does not select (it is not in the product), and a record with no
    // `#ReleaseOf` (no item to judge, a limit; the at-most-one half still runs).
    // `selectRelease` (memo-tools `model/variability.ts`) is the same definition in code and a test
    // holds the two equal. Limit: `variant` is followed transitively, so a variant that is itself a
    // variation point counts its own variants against its parent's.
    constraint def ReleaseSelectsOneVariantRule :> MemoConsistencyRule {
        @MemoIdentity { :>> providedId = "CR-ONT-090"; }
        attribute tailoring = RuleTailoringKind::invariant;
        attribute domain = RuleDomainKind::modelling;
        attribute obligation = RuleObligationKind::recommended;
        attribute appliesTo = "ReleaseRecord";
        attribute severity = RuleSeverityKind::error;
        attribute rationaleText = "A variation point is one choice. A record that selects the features of two of its variants builds both, and an approved or released record of an item that selects none of a variation point's variants builds neither, so it describes no single product.";
        attribute predicateExpression = "downstream(selectsFeature)->forAll(upstream(realizesFeature)->forAll(upstream(variant)->forAll(downstream(variant)->select(downstream(realizesFeature)->exists(upstream(selectsFeature)->exists(id == subject.id)))->size() <= 1))) and (not(attributes.status == 'ElementStatusKind::approved' or attributes.status == 'ElementStatusKind::released') or downstream(releaseOf)->forAll(downstream(composes)->select(attributes.isVariation == 'true')->forAll(not(downstream(variant)->exists(downstream(realizesFeature)->notEmpty())) or upstream(composes)->exists(upstream(variant)->notEmpty() and downstream(realizesFeature)->notEmpty() and not(downstream(realizesFeature)->exists(upstream(selectsFeature)->exists(id == subject.id)))) or downstream(variant)->select(downstream(realizesFeature)->exists(upstream(selectsFeature)->exists(id == subject.id)))->size() == 1)))";
        constraint { true }
    }
}
