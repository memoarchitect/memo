// A clinical procedure is a clinical workflow that treats something: it realizes the use cases of its
// indications and picks the strategies and therapy modalities it uses. Its scenarios hold the steps.
// Steps that several procedures share are written once, in a ClinicalWorkflow, and each procedure
// composes its scenario from them with `perform`. Activities, tasks, techniques, variants and
// resources use the base ontology.
//
// Where a procedure acts is not an attribute here. A step's `targets` (memo_architecture_operational_activities)
// reference the anatomy, the parts of the anatomy extension that a project generates from FMA, so
// the site is a typed part with its FMA code and not a second, coded string. How long a procedure
// takes is not an attribute either: a number is set on a level-2 activity, per variant, and rolled
// up (memo_architecture_operational_rollups); a typical duration on the level-1 workflow is a
// number entered where the principle says none belongs.
package memo_extension_clinical_procedures {
    private import memo_core_stdlib_quantities::*;
    private import ScalarValues::*;

    private import memo_core_terminology::*;
    private import memo_architecture_operational_workflows::*;
    private import memo_viewpoints_rendering::*;
    private import memo_core_common::MemoIdentity;
    private import memo_core_common::MemoPart;
    private import memo_core_relationships::MemoRelationship;

    part def ClinicalProcedureWorkflow specializes ClinicalWorkflow {
        @MemoIdentity { :>> label = "Clinical procedure workflow"; }
        attribute procedureCode : TerminologyCode[0..1];
        // The use case the procedure realizes already states what it is for. State it here only when
        // this procedure narrows it.
        attribute clinicalObjective : String[0..1];
        attribute anesthesiaRequirement : String[0..1];
    }

    // A procedure realizes one or more clinical use cases through RealizesUseCase.
    // Strategies and modalities are independent, reusable choices. They can
    // vary without copying the scenario or naming a particular product.
    abstract part def ProcedureOption specializes MemoPart {
        @MemoIdentity { :>> label = "Procedure option"; }
        attribute applicability : String[0..1];
    }
    part def ClinicalStrategy specializes ProcedureOption {
        @MemoIdentity { :>> label = "Clinical strategy"; }
    }
    part def TherapyModality specializes ProcedureOption {
        @MemoIdentity { :>> label = "Therapy modality"; }
    }

    // Each link states a selection, never a list of all possible combinations.
    connection def UsesProcedureOption :> MemoRelationship {
        @MemoIdentity { :>> label = "Uses procedure option"; }
        end procedureWorkflow : ClinicalWorkflow :>> source;
        end selectedOption : ProcedureOption :>> target;
    }
    connection def ExcludesProcedureOption :> MemoRelationship {
        @MemoIdentity { :>> label = "Excludes procedure option"; }
        end firstOption : ProcedureOption :>> source;
        end incompatibleOption : ProcedureOption :>> target;
    }

    // A package places its own kinds in the Model Explorer (the core ontology's classifications apply to the
    // core's). Without this the procedure workflow is listed in no domain, outside the level it is declared at.
    part explorerProceduresClassification : ExplorerClassification {
        @MemoIdentity { :>> providedId = "EXPL-031"; :>> label = "proceduresExplorerClassification"; }
        attribute :>> sourceNamespace = "procedures";
        attribute :>> explorerDomain = "architecture";
        attribute :>> explorerGroup = "operational";
    }
}
