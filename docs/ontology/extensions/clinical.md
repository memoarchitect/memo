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
| <span id="clinicalprocedureworkflow"></span>[`ClinicalProcedureWorkflow`](#clinicalprocedureworkflow) | A clinical workflow that treats an indication. It realizes one or more clinical use cases, uses procedure options, and can record its objective, anesthesia requirement and procedure code. Its scenarios and actions use the base Operational types. | [API](../../sysml-api/extensions/clinical/src/procedures/memo_clinical_procedures.md#clinicalprocedureworkflow) |

### Procedure options

| Element | Description | Declaration |
| --- | --- | --- |
| <span id="procedureoption"></span>[`ProcedureOption`](#procedureoption) | Abstract parent for a reusable choice a procedure makes, such as a strategy or a therapy modality. | [API](../../sysml-api/extensions/clinical/src/procedures/memo_clinical_procedures.md#procedureoption) |
| <span id="clinicalstrategy"></span>[`ClinicalStrategy`](#clinicalstrategy) | How the care team finds or reaches the treatment target, such as a mapping technique. | [API](../../sysml-api/extensions/clinical/src/procedures/memo_clinical_procedures.md#clinicalstrategy) |
| <span id="therapymodality"></span>[`TherapyModality`](#therapymodality) | The kind of therapy a procedure delivers, stated without naming a product. | [API](../../sysml-api/extensions/clinical/src/procedures/memo_clinical_procedures.md#therapymodality) |
| <span id="usesprocedureoption"></span>[`UsesProcedureOption`](#usesprocedureoption) | Connects a clinical workflow to an option it uses. | [API](../../sysml-api/extensions/clinical/src/procedures/memo_clinical_procedures.md#usesprocedureoption) |
| <span id="excludesprocedureoption"></span>[`ExcludesProcedureOption`](#excludesprocedureoption) | Connects two options that cannot be used together. | [API](../../sysml-api/extensions/clinical/src/procedures/memo_clinical_procedures.md#excludesprocedureoption) |

The [SysML reference](../../sysml-api/index.md) lists each definition’s direct and inherited features, including its parent types.
<!-- element-reference:end -->

Use the Clinical extension to say how an indication is treated. A procedure can also record a clinical objective, an anesthesia requirement and a controlled procedure code. Use cases, participants, scenarios, actions and resources already belong to the base Operational layer. The extension adds `ClinicalProcedureWorkflow`, with the strategies and therapy modalities a procedure can use. It also imports Anatomy so that procedure steps can refer to anatomical structures.

## Import the extension

Use the public package `memo_extension_clinical`. Its source is in `extensions/clinical/src/`. Make the base ontology and this source available to your SysML compiler. The Clinical package publicly imports Anatomy.

## Describe the procedure

Declare a `ClinicalProcedureWorkflow` for the procedure. Set `clinicalObjective` when it adds something to the use case, `anesthesiaRequirement` when it is known, and `procedureCode` when a controlled terminology applies. These are procedure details, not steps.

Place an `OperativeScenario` inside the workflow for each path through the procedure. Declare its steps as `OperativeAction` usages and order them with native SysML succession. Use `ClinicalUseCase` for the indication being treated and `RealizesUseCase` to connect the procedure to it. One procedure can realize several use cases. These four types come from the [Operational layer](../operational.md).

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

## Reuse steps by composition

Procedures often share most of their steps. Describe the shared steps once, in a `ClinicalWorkflow`, and let each procedure's scenario perform them with native `perform`. The procedure then adds only what differs. Do not copy the steps, and do not specialize one procedure from another.

```sysml
part sharedAssessment : ClinicalWorkflow {
    action common : OperativeScenario {
        action prepare : OperativeAction;
        action assess : OperativeAction;
        first prepare then assess;
    }
}

part screening : ClinicalProcedureWorkflow {
    action nominal : OperativeScenario {
        perform sharedAssessment.common.prepare;
        perform sharedAssessment.common.assess;
    }
}
```

## Add resources and anatomy

Use workflow-owned `WorkflowResource` parts for equipment, materials, information or space. An action's `instruments` references the resources used by that action. Use the base `User` type for people and native `perform` to assign an action to a participant.

The [Anatomy extension](anatomy.md) supplies the types used for anatomical targets. An action's `targets` references the relevant anatomical part. Selecting an anatomy library and assigning a target are separate steps: a selector is not itself an anatomical target.

Clinical evidence is a separate concern. The base `ClinicalEvaluation` type belongs to [Verification and validation](../verification-validation.md).
