# Clinical extension

Use the Clinical extension when a procedure needs a clinical objective, an anesthesia requirement or a controlled procedure code. Goals, participants, scenarios, actions and resources already belong to the base Operational layer. The extension adds one definition, ClinicalProcedureWorkflow. It also imports Anatomy so that procedure steps can refer to anatomical structures.

## Elements added by this extension

### Parts

| Definition | Parent | What it represents |
| --- | --- | --- |
| <span id="clinicalprocedureworkflow"></span>[`ClinicalProcedureWorkflow`](../../sysml-api/extensions/clinical/src/procedures/memo_clinical_procedures.md#clinicalprocedureworkflow) | `ClinicalWorkflow` | A clinical procedure workflow with its objective, anesthesia requirement and optional procedure code. Its scenarios and actions use the base Operational types. |

## Import the extension

Use the public package `memo_extension_clinical`. Its source is in `extensions/clinical/src/`. Make the base ontology and this source available to your SysML compiler. The Clinical package publicly imports Anatomy.

## Describe the procedure

Declare a `ClinicalProcedureWorkflow` for the procedure. Set `clinicalObjective` and `anesthesiaRequirement`; set `procedureCode` when a controlled terminology applies. These are procedure details, not steps.

Place an `OperativeScenario` inside the workflow for each path through the procedure. Declare its steps as `OperativeAction` usages and order them with native SysML succession. Use `ClinicalUseCase` for the clinical goal and `RealizesUseCase` to connect the workflow to that goal. These four types come from the [Operational layer](../operational.md).

```sysml
package clinical_assessment {
    private import memo::*;
    public import memo_extension_clinical::*;

    part assessment : ClinicalProcedureWorkflow {
        attribute :>> clinicalObjective = "Assess the patient's condition";
        attribute :>> anesthesiaRequirement = "None";
        action nominal : OperativeScenario {
            action acquireReading : OperativeAction;
            action assessReading : OperativeAction;
            first acquireReading then assessReading;
        }
    }
}
```

The workflow stores the procedure information. The scenario stores the ordered actions. A different path through the same procedure can be another scenario in that workflow.

## Add resources and anatomy

Use workflow-owned `WorkflowResource` parts for equipment, materials, information or space. An action's `instruments` references the resources used by that action. Use the base `User` type for people and native `perform` to assign an action to a participant.

The [Anatomy extension](anatomy.md) supplies the types used for anatomical targets. An action's `targets` references the relevant anatomical part. Selecting an anatomy library and assigning a target are separate steps: a selector is not itself an anatomical target.

Clinical evidence is a separate concern. The base `ClinicalEvaluation` type belongs to [Verification and validation](../verification-validation.md).
