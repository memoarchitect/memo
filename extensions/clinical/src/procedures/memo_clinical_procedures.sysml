// Clinical procedures. A procedure is one way to treat an indication. It is not a workflow: it HAS a
// workflow, and it also says what it treats, which anatomy it targets, how the team knows it is done,
// and what is hard or could be better about it today.
//
//   part leakRepair : ClinicalProcedure {
//       ref :>> indications = gastricLeak;
//       ref :>> targetAnatomy = stomach;
//       ref :>> workflow = wfLeakRepair;
//       part sealed : ClinicalEndpoint :> endpoints { doc /* No leak on the pressure test. */ }
//       part visibility : ClinicalChallenge :> challenges { doc /* The leak is hard to see behind the stomach. */ }
//   }
//
// Endpoints, challenges and opportunities belong to one procedure, so they are its own parts. The
// workflow, the indications and the anatomy are referenced: they stand on their own, and several
// procedures can treat one indication. Each procedure has a workflow of its own, which performs the
// steps it shares with others, so the use case it realizes and the choices it makes are one
// procedure's.
//
// A family of procedures is native specialization: an abstract `part def` that specializes
// `ClinicalProcedure`, and a specialization or usage for each member.
//
// What is not here, because something else already says it:
//   how it is done       the steps of the workflow's scenarios, access and anesthesia included
//   what can vary        a native `variation` step with one `variant` for each alternative; the
//                        procedure's scenario performs the variant it uses
//   the code             `codes`, on every MEMO part, in any number of code systems
//   how long it takes    `expectedDuration` on the steps
//   the use case         the workflow realizes it (`RealizesUseCase`)
//   the system           an operational workflow refines the clinical one; a procedure names no product
package memo_extension_clinical_procedures {
    private import Metaobjects::SemanticMetadata;
    private import ScalarValues::*;

    private import memo_architecture_operational_activities::*;
    private import memo_architecture_operational_workflows::*;
    private import memo_assurance_requirements_needs::*;
    private import memo_viewpoints_rendering::*;
    private import memo_core_common::*;
    private import memo_core_relationships::*;
    private import memo_extension_anatomy_vocabulary::*;

    part def ClinicalProcedure specializes MemoPart {
        @MemoIdentity { :>> label = "Clinical procedure"; }
        ref indications : ClinicalIndication[0..*];
        ref targetAnatomy : AnatomyEntity[0..*];
        ref workflow : ClinicalWorkflow[0..1];
        part endpoints : ClinicalEndpoint[0..*];
        part challenges : ClinicalChallenge[0..*];
        part opportunities : ClinicalOpportunity[0..*];
    }

    // The condition that is the reason for a procedure. The coded diagnosis is in `codes`.
    part def ClinicalIndication specializes MemoPart {
        @MemoIdentity { :>> label = "Clinical indication"; }
    }

    // The result that says the treatment is complete, checked by a step of the workflow. What the
    // patient gains from it is the use case's `successOutcome`.
    part def ClinicalEndpoint specializes MemoPart {
        @MemoIdentity { :>> label = "Clinical endpoint"; }
        // How it is judged: the measurement and the value that passes.
        attribute criterion : String[0..1];
    }

    // What is said about a procedure as it is practised today. Either kind leads to the needs that
    // answer it, and through them to requirements.
    abstract part def ClinicalInsight specializes MemoPart {
        @MemoIdentity { :>> label = "Clinical insight"; }
    }
    part def ClinicalChallenge specializes ClinicalInsight {
        @MemoIdentity { :>> label = "Clinical challenge"; }
    }
    part def ClinicalOpportunity specializes ClinicalInsight {
        @MemoIdentity { :>> label = "Clinical opportunity"; }
    }

    connection def ClinicalTreatsIndication :> MemoRelationship {
        @MemoIdentity { :>> label = "Treats indication"; }
        attribute :>> statedBy = "indications";
        end treatingProcedure : ClinicalProcedure :>> source;
        end treatedIndication : ClinicalIndication :>> target;
    }
    abstract connection clinicalTreatsIndicationLinks : ClinicalTreatsIndication[*];
    metadata def <clinicalTreatsIndication> ClinicalTreatsIndicationMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::ConnectionDefinition;
        :> annotatedElement : SysML::ConnectionUsage;
        :>> baseType = clinicalTreatsIndicationLinks meta SysML::Usage;
    }

    connection def ClinicalTargetsAnatomy :> MemoRelationship {
        @MemoIdentity { :>> label = "Targets anatomy"; }
        attribute :>> statedBy = "targetAnatomy";
        end targetingProcedure : ClinicalProcedure :>> source;
        end targetedAnatomy : AnatomyEntity :>> target;
    }
    abstract connection clinicalTargetsAnatomyLinks : ClinicalTargetsAnatomy[*];
    metadata def <clinicalTargetsAnatomy> ClinicalTargetsAnatomyMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::ConnectionDefinition;
        :> annotatedElement : SysML::ConnectionUsage;
        :>> baseType = clinicalTargetsAnatomyLinks meta SysML::Usage;
    }

    connection def ClinicalHasWorkflow :> MemoRelationship {
        @MemoIdentity { :>> label = "Has workflow"; }
        attribute :>> statedBy = "workflow";
        end procedure : ClinicalProcedure :>> source;
        end procedureWorkflow : ClinicalWorkflow :>> target;
    }
    abstract connection clinicalHasWorkflowLinks : ClinicalHasWorkflow[*];
    metadata def <clinicalHasWorkflow> ClinicalHasWorkflowMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::ConnectionDefinition;
        :> annotatedElement : SysML::ConnectionUsage;
        :>> baseType = clinicalHasWorkflowLinks meta SysML::Usage;
    }

    connection def ClinicalChecksEndpoint :> MemoRelationship {
        @MemoIdentity { :>> label = "Checks endpoint"; }
        end checkingStep : OperativeAction :>> source;
        end checkedEndpoint : ClinicalEndpoint :>> target;
    }
    abstract connection clinicalChecksEndpointLinks : ClinicalChecksEndpoint[*];
    metadata def <clinicalChecksEndpoint> ClinicalChecksEndpointMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::ConnectionDefinition;
        :> annotatedElement : SysML::ConnectionUsage;
        :>> baseType = clinicalChecksEndpointLinks meta SysML::Usage;
    }

    connection def ClinicalLeadsToNeed :> MemoRelationship {
        @MemoIdentity { :>> label = "Leads to need"; }
        attribute :>> isTrace = true;
        end insight : ClinicalInsight :>> source;
        end resultingNeed : Need :>> target;
    }
    abstract connection clinicalLeadsToNeedLinks : ClinicalLeadsToNeed[*];
    metadata def <clinicalLeadsToNeed> ClinicalLeadsToNeedMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::ConnectionDefinition;
        :> annotatedElement : SysML::ConnectionUsage;
        :>> baseType = clinicalLeadsToNeedLinks meta SysML::Usage;
    }

    // A package places its own kinds in the Model Explorer (the core ontology's classifications apply to the
    // core's). Without this a procedure is listed in no domain, outside the level it is declared at.
    part explorerProceduresClassification : ExplorerClassification {
        @MemoIdentity { :>> providedId = "EXPL-031"; :>> label = "proceduresExplorerClassification"; }
        attribute :>> sourceNamespace = "procedures";
        attribute :>> explorerDomain = "architecture";
        attribute :>> explorerGroup = "operational";
    }
}
