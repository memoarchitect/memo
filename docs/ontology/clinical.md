# Clinical procedure context

The clinical extension describes procedures using the common operational types. A clinical procedure model identifies the goal, possible paths, actions, resources and anatomical targets without selecting a device. A product-specific operational model can then describe how a selected device supports those actions and record its estimated time and resource use.

<a id="clinicalprocedureworkflow"></a>

The extension's current declaration is `ClinicalProcedureWorkflow`, a specialization of `ClinicalWorkflow`. It records the clinical objective, anesthesia requirement and an optional controlled `procedureCode`. Its scenarios and reusable actions use the shared operational types.

## Describe the procedure and its paths

The workflow is the analysis of the procedure. It is a part, not the procedure's step sequence. Own an `OperativeScenario` for each nominal or alternate path, and use `OperativeAction` definitions for the steps. Native succession supplies their order.

```sysml
package clinical_condition_assessment {
    private import memo::*;
    private import memo_extension_clinical::*;

    part careTeam : OperationalEntity;
    use case assessCondition : ClinicalUseCase {
        subject :>> supportingSystem = careTeam;
        attribute :>> useCaseKind = UseCaseKind::care;
    }

    part assessmentProcedure : ClinicalProcedureWorkflow {
        attribute :>> clinicalObjective = "Assess the patient's condition";
        action nominal : OperativeScenario {
            action acquireReading : OperativeAction;
            action assessReading : OperativeAction;
            first acquireReading then assessReading;
        }
    }

    connection : RealizesUseCase
        connect assessmentProcedure to assessCondition;
}
```

This baseline does not select a product or assign numerical performance estimates. A product-specific `OperationalWorkflow` can refine its steps and record that variant's time, resources and planned success probability.

## Connect resources and anatomical targets

Use workflow-owned `WorkflowResource` parts for equipment, consumables, information or space. An action's `instruments` references the resources it uses. Keep people as `User` resources and record who performs each step through native `perform`.

The clinical facade also imports the anatomy extension. An action's `targets` can reference the generated anatomy parts relevant to the work. The anatomical site then has a typed identity and terminology code rather than another free-text copy of its name.

## Interpret the clinical concepts in the diagram

<a id="clinicalprocedure"></a>

<a id="procedurevariant"></a>

<a id="clinicaltechnique"></a>

<a id="instrumentset"></a>

The diagram's `ClinicalProcedure` uses `ClinicalProcedureWorkflow` in the current extension. There are no separate declarations named `ProcedureVariant`, `ClinicalTechnique` or `InstrumentSet`. Use native variation and variants for selectable alternatives, reusable `OperativeAction` definitions for work, and workflow resources for instruments.

<a id="medicaldevice"></a>

There is also no `MedicalDevice` type in the current core or clinical extension. A `System` supplies the boundary, and `IntendedUse` records its medical purpose. The discrepancy between the diagram and the declared types is recorded for ontology review.

`ClinicalEvaluation` belongs to [Verification and validation](verification-validation.md), where the evaluation record and its supporting evidence can be explained together. The [Operational layer](operational.md) explains the shared goals, workflows, scenarios and actions used here.
