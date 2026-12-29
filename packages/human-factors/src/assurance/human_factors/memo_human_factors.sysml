// Human-factors assurance (IEC 62366-1; FDA HF guidance 2016). UseError
// relocated here from the former memo_architecture_context; hazard-related
// use scenarios and formative/summative evaluations complete the usability
// engineering chain: user → task → use error → hazard → risk control →
// usability validation.
package memo_assurance_human_factors {
    private import Metaobjects::SemanticMetadata;
    private import ScalarValues::*;

    private import memo_core_common::*;
    private import memo_core_enumerations_core::*;
    private import memo_core_enumerations_human_factors::*;
    private import memo_core_relationships::*;
    private import memo_architecture_operational_activities::*;
    private import memo_architecture_operational_scenarios::*;
    private import memo_architecture_operational_use_cases::*;

    // A step a user performs whose failure could cause serious harm (IEC 62366-1, FDA human factors
    // guidance). A step of any level becomes one by a second type: `action a : ClinicalStep, CriticalTask`.
    action def CriticalTask specializes ScenarioStep {
        @MemoIdentity { :>> label = "Critical task"; }
        attribute potentialHarm : String[0..1];
        attribute severityIfFailed : SeverityKind[0..1];
    }

    // IEC 62366-1 3.9.
    action def HazardRelatedUseScenario specializes OperativeScenario {
        @MemoIdentity { :>> label = "Hazard-related use scenario"; }
        attribute selectionRationale : String;
    }

    part def UseError specializes MemoPart {
        @MemoIdentity { :>> label = "Use error"; }
        attribute errorCategory : UseErrorCategoryKind;
        attribute severity : SeverityKind;
        attribute rootCauseType : String;
    }

    connection def CommitsUseError :> MemoRelationship {
        @MemoIdentity { :>> label = "Commits use error"; }
        attribute :>> isTrace = true;
        end task : ScenarioStep :>> source;
        end useError : UseError :>> target;
    }
    abstract connection commitsUseErrorLinks : CommitsUseError[*];
    metadata def <commitsUseError> CommitsUseErrorMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::ConnectionDefinition;
        :> annotatedElement : SysML::ConnectionUsage;
        :>> baseType = commitsUseErrorLinks meta SysML::Usage;
    }
    connection def EvaluatesTask :> MemoRelationship {
        @MemoIdentity { :>> label = "Evaluates task"; }
        attribute :>> isTrace = true;
        end evaluation : MemoEvidence :>> source;
        end task : ScenarioStep :>> target;
    }
    abstract connection evaluatesTaskLinks : EvaluatesTask[*];
    metadata def <evaluatesTask> EvaluatesTaskMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::ConnectionDefinition;
        :> annotatedElement : SysML::ConnectionUsage;
        :>> baseType = evaluatesTaskLinks meta SysML::Usage;
    }

    // ── Relations owned by this package ─────────────────────────────
    // Declared here, not in memo_core_relationships: their ends are typed
    // against types declared here, and core must not depend on a domain
    // package. The source end is untyped for the reason `Validates`' is: a UI
    // element is a part and a task is an action, so no one type spans both. The
    // target is the usability TEST — a validation case — and not the evidence
    // it produces; `ProducesEvidence` links the two.
    connection def TestedByUsability :> MemoRelationship {
        @MemoIdentity { :>> label = "Tested by usability"; }
        attribute :>> isTrace = true;
        end uiElementOrTask :>> source;
        end usabilityTest : MemoVerificationCase :>> target;
    }
    abstract connection testedByUsabilityLinks : TestedByUsability[*];
    metadata def <testedByUsability> TestedByUsabilityMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::ConnectionDefinition;
        :> annotatedElement : SysML::ConnectionUsage;
        :>> baseType = testedByUsabilityLinks meta SysML::Usage;
    }
    // A UI scenario realizes a functional scenario one layer up: each is a
    // OperativeScenario selected by scenarioKind rather than a separate definition.
    // Target is `MemoPart`. IEC 62366-1 scopes the user interface to every
    // means of interaction, so a use error lands wherever the user got it
    // wrong — a mis-keyed connector, a moulded marking, a tube routed
    // backwards — not only on a control. Narrowing this to an interaction
    // base made those unmodellable.
    connection def ErrorAtElement :> MemoRelationship {
        @MemoIdentity { :>> label = "Error at element"; }
        attribute :>> isTrace = true;
        end useError : UseError :>> source;
        end element : MemoPart :>> target;
    }
    abstract connection errorAtElementLinks : ErrorAtElement[*];
    metadata def <errorAtElement> ErrorAtElementMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::ConnectionDefinition;
        :> annotatedElement : SysML::ConnectionUsage;
        :>> baseType = errorAtElementLinks meta SysML::Usage;
    }
}
