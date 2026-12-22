// Operational actions (§7, §17). One `OperativeAction` (action def on
// MemoAction) is a unit of operational work; whether a User or the system
// performs it is a native `perform` relationship, not a subtype.
// A critical task is an OperativeAction with high/catastrophic criticality that
// a User performs — its failure could cause serious harm (IEC 62366-1 / FDA HF
// guidance) and it must trace to usability validation. Difficulty belongs to the
// action, never to an instrument: `expectedDifficulty` is the planned value, and a
// TaskDifficultyAssessment is the evidence for given users in a given context.
//
// An `OperativeAction` is a step at level 1 or an activity at level 2, by the use case whose
// scenario it is in (memo_architecture_operational_use_cases). Both are described the same way:
// who (native `perform` from a role or system part), what (the action), with what (`instruments`,
// which is the `Uses` relation), on what (`targets`), how long (`expectedDuration`) and how demanding
// (`expectedDifficulty`). At level 1 the instruments are generic kinds (a mapping catheter, never a
// product), and time and difficulty are what is typical whatever system is used. At level 2 they are
// the plan for one system, and only those are rolled up (memo_architecture_operational_rollups).
// `plannedSuccessProbability` differs by system, so it is level 2 only. Measured values are
// evidence, not attributes here.
//
// ─── A step opens into a flow ────────────────────────────────────────────
//
// The three levels have one shape: steps in order, each with who does it. A step at one level can
// open into a flow at the next, and what it opens into is always an ordered set of actions:
//
//   clinical step      the level-2 activities that refine it (`#refinement`), in their order. Each
//                      system's workflow has its own, so there is one flow for each system. The link
//                      is on the activity, because a clinical step names no product.
//   level-2 activity   when the system performs it, it `perform`s the `FunctionalFlow` that carries
//                      it out, or the one `SystemFunction` when a single function is enough. A flow
//                      is performed and not owned, so several activities can share it.
//
// The functions a flow performs, or an activity performs directly, are the first level of the
// function tree. The flow gives their order and the tree breaks them down.
//
// Alternatives for a step, of which a scenario uses one, are a native `variation action` nested in
// it, with one `variant action` for each: a variation point holds nothing but its variants, so the
// step around it keeps the performers, the time and the criticality. A scenario that reuses the step
// performs the step and, beside it, the variant or the nested steps it uses:
//
//   perform shared.closeWound;
//   perform shared.closeWound.method.staples;
package memo_architecture_operational_activities {
    private import memo_core_stdlib_quantities::*;
    private import Metaobjects::SemanticMetadata;
    private import ScalarValues::*;

    private import memo_core_common::*;
    private import memo_core_enumerations::*;
    private import memo_core_relationships::*;
    private import memo_architecture_operational_context_actors::*;
    private import memo_architecture_operational_context_use_context::*;

    enum def DemandLevelKind {
        enum minimal;
        enum low;
        enum moderate;
        enum high;
        enum extreme;
    }

    // A probability: a dimensionless quantity between 0 and 1.
    attribute def ProbabilityValue :> DimensionOneValue {
        assert constraint { self >= 0 [one] and self <= 1 [one] }
    }

    // One operational action / step. Who performs it — a human actor or the
    // system — is a relationship (native `perform`), not a subtype, so an
    // action can migrate from user- to system-performed (automation, as-is →
    // to-be) without changing type. This one type merges the former
    // OperationalActivity, UserTask, SystemAction and TaskStep: a "user task"
    // is simply an OperativeAction a User performs; finer steps are nested
    // OperativeActions. Human-factors fields (potentialHarm, severityIfFailed,
    // perceptualCue …) are optional, meaningful when a User is the performer.
    action def OperativeAction specializes MemoAction {
        @MemoIdentity { :>> label = "Operative action"; }
        attribute trigger : String;
        attribute preCondition : String;
        attribute postCondition : String;
        attribute criticality : CriticalityKind;
        attribute taskGoal : String;
        // How long the step should take and how demanding it should be. Typical at level 1, planned
        // for one system at level 2.
        attribute expectedDuration : DurationValue;
        attribute expectedDifficulty : DemandLevelKind[0..1];
        // The planned chance the step succeeds; a number, so level 2 only.
        attribute plannedSuccessProbability : ProbabilityValue[0..1];
        // With what, and on what: the resources the step uses and the parts it acts on, whatever
        // they are (anatomy, a needle, a specimen, the instrument itself). A `WorkflowResource` listed
        // in `instruments` is a passive thing the step `Uses` (memo_architecture_operational_workflows).
        // People and systems are listed only for their cost: they `perform` the step.
        ref instruments : MemoResource[0..*];
        ref targets : MemoPart[0..*];
        attribute frequencyOfUse : String;
        attribute potentialHarm : String[0..1];
        attribute severityIfFailed : SeverityKind[0..1];
        attribute automated : Boolean;
        attribute perceptualCue : String;
        attribute feedbackExpected : String;
    }

    // Difficulty of a task in a particular context. Associated by typed
    // references, not inheritance; assessments are evidence-bearing.
    part def TaskDifficultyAssessment specializes MemoPart {
        @MemoIdentity { :>> label = "Task difficulty assessment"; }
        attribute overallDifficulty : DemandLevelKind;
        attribute physicalDemand : DemandLevelKind;
        attribute cognitiveDemand : DemandLevelKind;
        attribute perceptualDemand : DemandLevelKind;
        attribute dexterityDemand : DemandLevelKind;
        attribute coordinationDemand : DemandLevelKind;
        attribute timePressure : DemandLevelKind;
        attribute trainingDemand : DemandLevelKind;
        attribute ergonomicDemand : DemandLevelKind;
        attribute environmentalDemand : DemandLevelKind;
        attribute assessor : String;
        attribute assessmentMethod : String;

        ref userPopulation : User[0..1];
        ref useEnvironment : UseEnvironment[0..1];
        ref instrument : MemoPart[0..1];
        ref scenario : MemoPart[0..1];
    }

    // What a step acts on. Written once, on the step, as `ref :>> targets = stomach;`.
    connection def ActsOn :> MemoRelationship {
        @MemoIdentity { :>> label = "Acts on"; }
        attribute :>> statedBy = "targets";
        end actingStep : OperativeAction :>> source;
        end actedOnPart : MemoPart :>> target;
    }
    abstract connection actsOnLinks : ActsOn[*];
    metadata def <actsOn> ActsOnMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::ConnectionDefinition;
        :> annotatedElement : SysML::ConnectionUsage;
        :>> baseType = actsOnLinks meta SysML::Usage;
    }

    connection def AssessesDifficulty :> MemoRelationship {
        @MemoIdentity { :>> label = "Assesses difficulty"; }
        end assessment : TaskDifficultyAssessment :>> source;
        end task : OperativeAction :>> target;
    }
    abstract connection assessesDifficultyLinks : AssessesDifficulty[*];
    metadata def <assessesDifficulty> AssessesDifficultyMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::ConnectionDefinition;
        :> annotatedElement : SysML::ConnectionUsage;
        :>> baseType = assessesDifficultyLinks meta SysML::Usage;
    }
}
