// Use cases. A UseCase is what a person or organization wants to achieve with
// system support. Clinical, service,
// manufacturing, and development use cases specialize the same base.
//
// A use case is at one of two levels, and the level is its own type (`ClinicalUseCase` or
// `OperationalUseCase`), kept in agreement with its subject by CR-ONT-093.
// Level 1 is clinical: the subject is an `OperationalEntity` (the care team, the setting), the
// use case names no product, and nothing under it carries a likelihood, a success probability or a
// cost.
// Level 2 is a black box: the subject is a `System` or `SystemOfSystems`, one variant of a
// platform, and its procedure flow carries the planned numbers (time, cost, success, likelihood) for
// that variant. A level-2 activity refines the level-1 step it carries out by upward
// `#refinement`, so one level-1 use case is the shared baseline of every variant. Reusable
// services of the system (dock, teleoperate) are level-2 use cases that a procedure flow
// `include`s, never copies. The level below, how the system does its share, is the Functional
// layer, reached by `perform`.
package memo_architecture_operational_use_cases {
    private import Metaobjects::SemanticMetadata;
    private import ScalarValues::*;

    private import memo_core_common::*;
    private import memo_core_enumerations::*;
    private import memo_core_relationships::*;
    private import memo_architecture_operational_context_actors::*;
    private import memo_architecture_operational_context_use_context::*;
    private import memo_assurance_requirements_needs::*;

    enum def UseCaseKind {
        enum care;
        enum service;
        enum manufacturing;
        enum development;
    }

    // Specializes the STANDARD library use case as well as MEMO's base. Before
    // this it specialized only `MemoUseCase` and so shadowed `UseCases::UseCase`
    // — same name, same metaclass, none of the semantics — which is why the
    // subject/actor features below had to be re-declared by hand instead of
    // being inherited. The wrapper survives only to carry the display label and
    // lifecycle status; identity comes from `@MemoIdentity`.
    abstract use case def UseCase :> MemoUseCase, UseCases::UseCase {
        @MemoIdentity { :>> label = "Use case"; }
        // What the use case achieves, in one sentence.
        attribute useCaseStatement : String;
        attribute trigger : String;
        attribute preCondition : String;
        attribute successOutcome : String;
        attribute failureOutcome : String;
        attribute postCondition : String;
        // clinical / service / manufacturing / development
        attribute useCaseKind : UseCaseKind;

        // The device or system under consideration supports the use case. Native
        // `subject`, not `ref`: SysIDE requires an explicit subject before
        // declaring `actor` (the BNF `CaseBodyItem` allows either order, and
        // stating `subject` explicitly is valid under every compiler), and "the
        // device/system under consideration" is exactly what a case's subject
        // means.
        subject supportingSystem : MemoPart[0..1];
        ref useContext : UseContext[0..1];
        // Who takes part is native `actor` (`actor <role> = <participant>;`),
        // inherited from `UseCases::UseCase`. Which actor initiates is carried
        // by the actor's name, as the note below says.
    }

    // The two levels are types, declared and not derived. A clinical use case has an
    // `OperationalEntity` (the care team, the setting) as its subject, names no product; an operational use case has a `System` or `SystemOfSystems`, one variant of a platform.
    // CR-ONT-093 keeps the declared type and the subject in agreement. `UseCase` is abstract: a
    // project states which level each use case is at.
    use case def ClinicalUseCase :> UseCase {
        @MemoIdentity { :>> label = "Clinical use case"; }
    }
    use case def OperationalUseCase :> UseCase {
        @MemoIdentity { :>> label = "Operational use case"; }
    }

    connection def Motivates :> MemoRelationship {
        @MemoIdentity { :>> label = "Motivates"; }
        attribute :>> isTrace = true;
        end motivatingNeed : Need :>> source;
        end motivatedUseCase : UseCase :>> target;
    }
    abstract connection motivatesLinks : Motivates[*];
    metadata def <motivates> MotivatesMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::ConnectionDefinition;
        :> annotatedElement : SysML::ConnectionUsage;
        :>> baseType = motivatesLinks meta SysML::Usage;
    }
    // Who initiates or takes part in a use case is native `actor`: write `actor
    // <role> = <existingElement>;` inside the use case. Native `actor` does not
    // distinguish an initiating actor from a participating one; that is in how
    // the actor is named on the use case. UML use-case decomposition is native
    // `include use case` / `include`. SysML v2 has no use-case `extend` (the
    // textual BNF defines IncludeUseCaseUsage and nothing for extend), and MEMO
    // does not add one: an optional path through a use case is an alternate
    // scenario, not a second use case.
}
