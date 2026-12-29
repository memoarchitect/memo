package memo_architecture_operational_use_cases_clinical {
    private import Metaobjects::SemanticMetadata;
    private import ScalarValues::*;
    private import memo_core_common::*;
    private import memo_core_relationships::*;
    private import memo_architecture_operational_context_actors::*;
    private import memo_architecture_operational_context_use_context::*;
    private import memo_architecture_operational_use_cases::*;

    // The two levels are types, declared and not derived. A clinical use case has an
    // `OperationalEntity` (the care team, the setting) as its subject, names no product; an operational use case has a `System` or `SystemOfSystems`, one variant of a platform.
    // CR-ONT-093 keeps the declared type and the subject in agreement. `UseCase` is abstract: a
    // project states which level each use case is at.
    use case def ClinicalUseCase :> UseCase {
        @MemoIdentity { :>> label = "Clinical use case"; }
    }
}
