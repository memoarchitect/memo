# Clinical extension

<!-- layer-element-overview:start -->
[![All definitions in the clinical extension, grouped by purpose, with their SysML kinds and parent types.](../../assets/ontology/elements-extension-clinical.svg){ .memo-presentation-graphic }](../../assets/ontology/elements-extension-clinical.svg)

[How to read the diagrams](../foundations/index.md#how-to-read-the-figures). Dashed cards show parent types defined outside the group. Each card names its direct parents.

[Open the diagram](../../assets/ontology/elements-extension-clinical.svg) · [Download the editable diagrams](../../assets/ontology/extension-element-overviews.drawio)
<!-- layer-element-overview:end -->

<!-- element-reference:start -->
## Element reference

### Procedure workflows

| Element | Description | Declaration |
| --- | --- | --- |
| <span id="clinicalprocedureworkflow"></span>[`ClinicalProcedureWorkflow`](#clinicalprocedureworkflow) | A clinical procedure workflow with its objective, anesthesia requirement and optional procedure code. Its scenarios and actions use the base Operational types. | [API](../../sysml-api/extensions/clinical/src/procedures/memo_clinical_procedures.md#clinicalprocedureworkflow) |

The [SysML reference](../../sysml-api/index.md) lists each definition’s direct and inherited features, including its parent types.
<!-- element-reference:end -->

Use the Clinical extension when a procedure needs a clinical objective, an anesthesia requirement or a controlled procedure code. Goals, participants, scenarios, actions and resources already belong to the base Operational layer. The extension adds one definition, ClinicalProcedureWorkflow. It also imports Anatomy so that procedure steps can refer to anatomical structures.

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
