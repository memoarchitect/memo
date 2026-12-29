# Clinical extension

Use the Clinical extension to describe a procedure: one way to treat an indication. Use cases, workflows, steps, participants and resources already belong to the base Operational layer. The extension adds `ClinicalProcedure`, a kind of clinical use case. It has a clinical workflow, and says what a use case alone does not: the indication, the target anatomy, the endpoint, and what is hard or could be better today. It imports Anatomy, so that a procedure and its steps can refer to anatomical structures.

[Element reference and diagram](#element-reference)

## Import the extension

Use the public package `memo_extension_clinical`. Its source is in `extensions/clinical/src/`. It is part of the ontology, so `import memo::*` brings it in, and it can be installed on its own as `@memoarchitect/extension-clinical`. It does not bring anatomy in: a target can be any [`AnatomyEntity`](anatomy-base.md), and a project adds the [anatomy packages](anatomy.md#choose-a-package) it uses.

## Describe the procedure

A procedure is a use case: one element, with one name. It is not a workflow. It *has* one. Declare a `use case` typed by `ClinicalProcedure` and fill in what you know.

| Question | Write |
| --- | --- |
| What does the team set out to do? | `useCaseStatement`, `trigger` and `successOutcome`, as in every use case |
| Who takes part? | native `actor` |
| What does it treat? | `indications`, each a `ClinicalIndication` |
| Where in the body? | `targetAnatomy`, parts typed by your anatomy library |
| How is it done? | `workflow`, a `ClinicalWorkflow` |
| How does the team know it is done? | an owned `ClinicalEndpoint`, with its `criterion` |
| What is hard today, and what could be better? | owned `ClinicalChallenge` and `ClinicalOpportunity` parts |

[![The procedure links reflux to the target anatomy, workflow and endpoint.](../../assets/modeling/clinical-endpoint.svg){ .memo-presentation-graphic }](../../assets/modeling/clinical-endpoint.svg)

```sysml
part reflux : ClinicalIndication;

use case assessment : ClinicalProcedure {
    attribute :>> useCaseStatement = "Find out whether acid reaches the esophagus.";
    ref :>> indications = reflux;
    ref :>> targetAnatomy = stomach;
    ref :>> workflow = wfAssessment;
    part acidMeasured : ClinicalEndpoint :> endpoints {
        attribute :>> criterion = "Acid exposure is recorded for the planned time";
    }
}
```

Procedure and diagnosis codes go in `codes`, which every MEMO part and use case has. Access and anesthesia are steps of the workflow. The `workflow` reference is the only link between a procedure and its workflow: do not add a `RealizesUseCase` connection.

A challenge or an opportunity can lead to a need with `ClinicalLeadsToNeed`. The need then leads to requirements in the usual way.

## Reuse steps by composition

Procedures often share most of their steps. Write the shared steps once, in a `ClinicalWorkflow`. Give each procedure a workflow of its own whose scenario performs them with native `perform`, and add only what differs. Do not copy the steps.

Group procedures as use cases are grouped: `use case assessment : ClinicalProcedure :> refluxProcedures` is a kind of `refluxProcedures`, which needs no workflow of its own. A procedure that is sometimes carried out during another is included by it, with `include`.

[![The nominal scenario performs the two shared steps and specifies their order.](../../assets/modeling/shared-steps.svg){ .memo-presentation-graphic }](../../assets/modeling/shared-steps.svg)

```sysml
part shared : ClinicalWorkflow {
    action steps : ClinicalScenario {
        action prepare : ClinicalStep;
        action assess : ClinicalStep;
    }
}

part wfAssessment : ClinicalWorkflow {
    action nominal : ClinicalScenario {
        perform shared.steps.prepare;
        perform shared.steps.assess;
        first prepare then assess;
    }
}
```

## State the alternatives of a step

When a step can be done in ways that exclude each other, nest a native `variation` in it, with one `variant` for each way. The procedure's scenario performs the step and the variant it uses.

[![The treat step offers two mutually exclusive variants of energy, heat and cold.](../../assets/modeling/step-variants.svg){ .memo-presentation-graphic }](../../assets/modeling/step-variants.svg)

```sysml
action treat : ClinicalStep {
    variation action energy : ClinicalStep {
        variant action heat : ClinicalStep;
        variant action cold : ClinicalStep;
    }
}
```

Techniques that can be used together are not alternatives. Write them as ordinary nested steps, and perform the ones the procedure uses.

## Check the endpoint and go back

Connect the step that judges the endpoint to it with `ClinicalChecksEndpoint`. Write what happens next with a native decision: end the case when the endpoint is met, and go back to an earlier step when it is not. A path that stops the case early is a scenario of its own, with `scenarioKind` set to `alternate`.

## Open a step into a system's flow

A clinical workflow names no system. An operational step that a system takes part in points up to the clinical step it details, with `#refinement`. The operational steps that refine one clinical step, in the order of their workflow, are that system's flow for it. An operational step the system performs opens in turn into a `FunctionalFlow`, or one function, with `perform`.

## Add instruments and subtype them

An instrument is a passive thing a step uses. A person or a system performs the step, and the step lists its instruments. `ClinicalInstrument` is the base type, and `ClinicalCatheter` and `ClinicalStapler` are two families of it. Declare the types your field needs by specializing the nearest one, as deep as you need.

[![The catheter and sheath have distinct types and share one clinical step.](../../assets/modeling/instruments.svg){ .memo-presentation-graphic }](../../assets/modeling/instruments.svg)

```sysml
part def AblationCatheter specializes ClinicalCatheter;
part def IrrigatedAblationCatheter specializes AblationCatheter;
part def Sheath specializes ClinicalInstrument;

part ablationCatheter : AblationCatheter;
part sheath : Sheath;

action ablate : ClinicalStep {
    ref :>> instruments = (ablationCatheter, sheath);
}
```

A clinical step uses a generic type and names no product. When a product is such an instrument, say so where the product is defined: `part def OurCatheter specializes System, AblationCatheter`. An operational step can then use the product itself.

## Add resources and anatomy

Use workflow-owned `WorkflowResource` parts for equipment, materials, information or space. An action's `instruments` lists them with its instruments, each a `Uses` link. Use the base `User` type for people and native `perform` to assign an action to a participant.

The [Anatomy extension](anatomy.md) supplies the types used for anatomical targets. A step's `targets` names the anatomy it acts on when it is the same for every procedure. A step shared by several procedures leaves it out, because the target is the procedure's `targetAnatomy`.

Clinical evidence is a separate concern. The base `ClinicalEvaluation` type belongs to [Verification and validation](../verification-validation.md).

<!-- element-reference:start -->
## Element reference

<!-- layer-element-overview:start -->
[![All definitions in the clinical extension, grouped by purpose, with their SysML kinds and parent types.](../../assets/ontology/elements-extension-clinical.svg){ .memo-presentation-graphic }](../../assets/ontology/elements-extension-clinical.svg)

[How to read the diagrams](../foundations/index.md#how-to-read-the-figures). Dashed cards show parent types defined outside the group. Each card names its direct parents.

[Open the diagram](../../assets/ontology/elements-extension-clinical.svg) · [Download the editable diagrams](../../assets/ontology/extension-element-overviews.drawio)
<!-- layer-element-overview:end -->

### Procedures

| Element | Description | Declaration |
| --- | --- | --- |
| <span id="clinicalprocedure"></span>[`ClinicalProcedure`](#clinicalprocedure) | One way to treat an indication. It has a clinical workflow, and states its indications, target anatomy, endpoints, challenges and opportunities. It names no product. | [API](../../sysml-api/extensions/clinical/src/procedures/memo_clinical_procedures.md#clinicalprocedure) |
| <span id="clinicalindication"></span>[`ClinicalIndication`](#clinicalindication) | The condition that is the reason for a procedure. The coded diagnosis goes in `codes`. | [API](../../sysml-api/extensions/clinical/src/procedures/memo_clinical_procedures.md#clinicalindication) |
| <span id="clinicalendpoint"></span>[`ClinicalEndpoint`](#clinicalendpoint) | The result that says the treatment is complete, with the criterion it is judged by. | [API](../../sysml-api/extensions/clinical/src/procedures/memo_clinical_procedures.md#clinicalendpoint) |

### Instruments

| Element | Description | Declaration |
| --- | --- | --- |
| <span id="clinicalinstrument"></span>[`ClinicalInstrument`](#clinicalinstrument) | A passive thing a step uses. Specialize it for each type of instrument. | [API](../../sysml-api/extensions/clinical/src/instruments/memo_clinical_instruments.md#clinicalinstrument) |
| <span id="clinicalcatheter"></span>[`ClinicalCatheter`](#clinicalcatheter) | A tube placed in a vessel, duct or cavity. | [API](../../sysml-api/extensions/clinical/src/instruments/memo_clinical_instruments.md#clinicalcatheter) |
| <span id="clinicalstapler"></span>[`ClinicalStapler`](#clinicalstapler) | An instrument that joins or closes tissue with staples. | [API](../../sysml-api/extensions/clinical/src/instruments/memo_clinical_instruments.md#clinicalstapler) |

### Challenges and opportunities

| Element | Description | Declaration |
| --- | --- | --- |
| <span id="clinicalinsight"></span>[`ClinicalInsight`](#clinicalinsight) | Abstract parent for what is said about a procedure as it is practised today. | [API](../../sysml-api/extensions/clinical/src/procedures/memo_clinical_procedures.md#clinicalinsight) |
| <span id="clinicalchallenge"></span>[`ClinicalChallenge`](#clinicalchallenge) | Something that is hard, slow or risky about the procedure today. | [API](../../sysml-api/extensions/clinical/src/procedures/memo_clinical_procedures.md#clinicalchallenge) |
| <span id="clinicalopportunity"></span>[`ClinicalOpportunity`](#clinicalopportunity) | Something about the procedure that could be better than it is today. | [API](../../sysml-api/extensions/clinical/src/procedures/memo_clinical_procedures.md#clinicalopportunity) |

### Relationships

| Element | Description | Declaration |
| --- | --- | --- |
| <span id="clinicaltreatsindication"></span>[`ClinicalTreatsIndication`](#clinicaltreatsindication) | Links a procedure to an indication it treats. It is written as the procedure's `indications`. | [API](../../sysml-api/extensions/clinical/src/procedures/memo_clinical_procedures.md#clinicaltreatsindication) |
| <span id="clinicaltargetsanatomy"></span>[`ClinicalTargetsAnatomy`](#clinicaltargetsanatomy) | Links a procedure to the anatomy it treats. It is written as the procedure's `targetAnatomy`. | [API](../../sysml-api/extensions/clinical/src/procedures/memo_clinical_procedures.md#clinicaltargetsanatomy) |
| <span id="clinicalhasworkflow"></span>[`ClinicalHasWorkflow`](#clinicalhasworkflow) | Links a procedure to its clinical workflow. It is written as the procedure's `workflow`. | [API](../../sysml-api/extensions/clinical/src/procedures/memo_clinical_procedures.md#clinicalhasworkflow) |
| <span id="clinicalchecksendpoint"></span>[`ClinicalChecksEndpoint`](#clinicalchecksendpoint) | Connects the step that judges an endpoint to that endpoint. | [API](../../sysml-api/extensions/clinical/src/procedures/memo_clinical_procedures.md#clinicalchecksendpoint) |
| <span id="clinicalleadstoneed"></span>[`ClinicalLeadsToNeed`](#clinicalleadstoneed) | Connects a challenge or an opportunity to a need that answers it. | [API](../../sysml-api/extensions/clinical/src/procedures/memo_clinical_procedures.md#clinicalleadstoneed) |

### Relationship keywords

| Element | Description | Declaration |
| --- | --- | --- |
| <span id="clinicaltreatsindicationmetadata"></span>[`ClinicalTreatsIndicationMetadata`](#clinicaltreatsindicationmetadata) | The keyword `#clinicalTreatsIndication` for a `ClinicalTreatsIndication` connection. | [API](../../sysml-api/extensions/clinical/src/procedures/memo_clinical_procedures.md#clinicaltreatsindicationmetadata) |
| <span id="clinicaltargetsanatomymetadata"></span>[`ClinicalTargetsAnatomyMetadata`](#clinicaltargetsanatomymetadata) | The keyword `#clinicalTargetsAnatomy` for a `ClinicalTargetsAnatomy` connection. | [API](../../sysml-api/extensions/clinical/src/procedures/memo_clinical_procedures.md#clinicaltargetsanatomymetadata) |
| <span id="clinicalhasworkflowmetadata"></span>[`ClinicalHasWorkflowMetadata`](#clinicalhasworkflowmetadata) | The keyword `#clinicalHasWorkflow` for a `ClinicalHasWorkflow` connection. | [API](../../sysml-api/extensions/clinical/src/procedures/memo_clinical_procedures.md#clinicalhasworkflowmetadata) |
| <span id="clinicalchecksendpointmetadata"></span>[`ClinicalChecksEndpointMetadata`](#clinicalchecksendpointmetadata) | The keyword `#clinicalChecksEndpoint` for a `ClinicalChecksEndpoint` connection. | [API](../../sysml-api/extensions/clinical/src/procedures/memo_clinical_procedures.md#clinicalchecksendpointmetadata) |
| <span id="clinicalleadstoneedmetadata"></span>[`ClinicalLeadsToNeedMetadata`](#clinicalleadstoneedmetadata) | The keyword `#clinicalLeadsToNeed` for a `ClinicalLeadsToNeed` connection. | [API](../../sysml-api/extensions/clinical/src/procedures/memo_clinical_procedures.md#clinicalleadstoneedmetadata) |

The [SysML reference](../../sysml-api/index.md) lists each definition’s direct and inherited features, including its parent types.
<!-- element-reference:end -->
