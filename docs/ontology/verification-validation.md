# Verification and validation

Use the verification and validation model to specify an assessment and record its results. Define the target, method and acceptance criteria in a case. Record each execution separately so its observations and verdict remain associated with the tested item and configuration.

Verification asks whether the specified obligations are met. Validation asks whether the user achieves what they set out to do in its intended context. Both need traceable evidence, but they can involve different targets, methods and participants.

[Element reference and diagram](#element-reference)

## Define the checking plan

<a id="verificationcase"></a>

`VerificationCase` is a native verification behavior that also carries MEMO's protocol properties. State its `methodKind` and `acceptanceCriteria`. Add the test level, environment, sample size and rationale when they apply. Identify what the case checks through its native subject or verification members.

<a id="teststep"></a>

`TestStep` is a reusable protocol action. It records the step action, expected result and referenced item. `PerformsStep` connects a case to a step and records its sequence. Keep an expected result separate from the observation produced by an execution.

<a id="validationcase"></a>

`ValidationCase` records the validation method, user participation, acceptance criteria and clinical context. `Validates` points from the use case, task or other claim being validated to the case. For an operational path, native `perform` can identify the scenario executed during the assessment.

## Record each execution as evidence

<a id="testrun"></a>

`TestRun` records one verification execution. It specializes `MemoEvidence` and adds verdict, execution time, tested software version and measured values. `testedItem` identifies what was exercised. `testedConfiguration` identifies the relevant `ReleaseRecord` configuration.

`ProducesEvidence` connects the case to the evidence it produced. One case can have several runs, including runs against different versions. Keep them separate so later results do not overwrite the basis of an earlier review. `TestRun` also supports optional telemetry attachments (`telemetryUri`, `telemetryFormat` such as `mcap`/`parquet`/`csv`, `plotLayoutRef`, and `anomalySummary`) for linking bench or HIL recordings (e.g. PlotJuggler logs) directly to verification evidence.

## Organize test suites with `TestWorkflow` and `TestScenario`

<a id="testworkflow"></a>
<a id="testscenario"></a>

Model automated or manual test suites around functional flows using `TestWorkflow` (specializing `Workflow`) and `TestScenario` (specializing `Scenario`). Each `TestScenario` exercises product functions via native `perform` or `ExercisesFunction`; when those functions satisfy requirements (`satisfy`), MEMO resolves **transitive `Test → Function → Requirement`** verification coverage alongside direct `VerifiedBy` links.

```sysml
package condition_monitor_test_workflow {
    private import memo::*;

    requirement alertResponse : Requirement {
        doc /* The indication shall start within one second. */
    }
    action indicateCondition : SystemFunction;
    satisfy alertResponse by indicateCondition;

    part monitorVerificationSuite : TestWorkflow {
        attribute :>> automated = true;
        attribute :>> testCategory = TestCategoryKind::software;
        attribute :>> testLevel = TestLevelKind::system;
        attribute :>> testEnvironment = TestEnvironmentKind::bench;

        action nominalAlertScenario : TestScenario {
            attribute :>> scenarioKind = ScenarioKind::nominal;
            attribute :>> automated = true;
            perform indicateCondition;
        }
    }
    connection : ExercisesFunction connect monitorVerificationSuite.nominalAlertScenario to indicateCondition;
}
```

[![The test checks alertResponse. The run exercises indicateCondition and records the verdict.](../assets/modeling/monitor-run.svg){ .memo-presentation-graphic }](../assets/modeling/monitor-run.svg)

```sysml
package condition_monitor_verification {
    private import memo::*;

    requirement alertResponse : Requirement {
        doc /* The indication shall start within one second. */
    }
    action indicateCondition : ComponentFunction;
    satisfy alertResponse by indicateCondition;
    verification responseTest : VerificationCase {
        subject verified : Base::Anything = alertResponse;
        attribute :>> methodKind = MemoVerificationMethodKind::test;
        attribute :>> acceptanceCriteria = "The indication starts within one second";
    }
    part responseRun : TestRun {
        attribute :>> verdict = VerificationCases::VerdictKind::pass;
        attribute :>> resultSummary = "The example execution met the response criterion";
        ref :>> testedItem = indicateCondition;
    }

    connection : ProducesEvidence
        connect responseTest to responseRun;
}
```

The example declares a passing run to illustrate the relationship. An actual run must supply observations from the tested configuration. Later executions use separate records, including executions that fail or assess a revised version.

## Parametric analysis (`MemoAnalysisCase`) and `assume`/`require` gating

Use `MemoAnalysisCase` (specializing `AnalysisCases::AnalysisCase`) together with native `calc def` blocks to keep quantitative engineering analyses (thermal margins, flow budgets, memory/timing budgets) inside the model. On requirements, `assume constraint` expressions gate `require constraint` evaluation in MEMO's validator: when an `assume` predicate evaluates to `false`, the gated `require` constraint is treated as not applicable rather than failing.

## Choose the evidence record that fits

`MemoEvidence` supports general evidence with a kind, version, provenance and result summary. Choose a more specific subtype when it supplies the needed structure. A test execution uses `TestRun`; a screen image uses `ScreenCapture`; security findings and reports have their own records.

Use measured values with their quantity and unit. A number without its criterion or tested context cannot explain what was established. A report link alone also leaves the model unable to identify which claim or configuration it supports.

<a id="clinicalevaluation"></a>

`ClinicalEvaluation` records an evaluation stage, clinical data source and conclusion. Its current definition specializes `MemoPart`, not `MemoEvidence`. It therefore does not inherit the general evidence fields. Keep the evaluation's source and supporting records explicit rather than assuming the type supplies that provenance automatically.

## List the documents of a release

<a id="documentdefinition"></a>

A design history is a list of documents, and the document a release has for each. The two are kept apart. `DocumentDefinition` says a document is expected: its number, title and kind. It holds no content, so a document is on the list whether MEMO builds it, another system holds it, or nobody has written it yet. `templateId` names the template MEMO builds it from, and is left out for a document held elsewhere.

<a id="indesignhistoryof"></a>

`#InDesignHistoryOf` puts a definition on the list of a system. One definition can be on the lists of several systems.

<a id="documentrevision"></a>

`DocumentRevision` is the document itself, as approved. It is a release record of its definition, with its `revision`, `status` and the `uri` where it is held. A release `#Contains` the revisions it was made with:

[![The release contains revision B. The document definition links to the system design history.](../assets/modeling/plan-revision.svg){ .memo-presentation-graphic }](../assets/modeling/plan-revision.svg)

```sysml
part docRiskPlan : DocumentDefinition {
    @MemoIdentity { :>> label = "Risk management plan"; }
    attribute :>> documentNumber = "DOC-1001";
}
#InDesignHistoryOf dependency from docRiskPlan to PumpSystem;

part docRiskPlan_B : DocumentRevision {
    attribute :>> revision = "B";
    attribute :>> uri = "https://plm.example/DOC-1001/B";
}
#ReleaseOf dependency from docRiskPlan_B to docRiskPlan;
#Contains dependency from pumpRelease to docRiskPlan_B;
```

An approved or released product contains a revision of every document on its system's list (CR-MED-116).

## Review coverage and applicability separately

A requirement can be linked to a case while the current design has no applicable passing run. A new input path, changed operating condition or revised implementation can invalidate the assumed coverage without breaking the link.

Review the target, method, exercised scenario, acceptance criterion and configuration together. [Why MEMO](../why/index.md) explains this distinction through a design-change example. The [verification API](../sysml-api/assurance/verification_validation/memo_assurance.md) records exact case and run declarations.

<a id="evidence"></a>

### MeasuredValue

Each `MeasuredValue` pairs a named `criterion` with a quantity in `value`. Store it on the test run's `measuredValues` list. Keep the unit with the quantity, so a measured response time cannot be confused with a unitless number or the procedure's allowed limit.

<!-- element-reference:start -->
## Element reference

<!-- layer-element-overview:start -->
[![All elements in the verification and validation, grouped by purpose, with their SysML kinds and parent types.](../assets/ontology/elements-verification-validation.svg){ .memo-presentation-graphic }](../assets/ontology/elements-verification-validation.svg)

[How to read the diagrams](foundations/index.md#how-to-read-the-figures).

[Open the diagram](../assets/ontology/elements-verification-validation.svg) · [Download the editable diagrams](../assets/ontology/layer-element-overviews.drawio)
<!-- layer-element-overview:end -->

### Assessment plans and protocol steps

| Element | Description | Declaration |
| --- | --- | --- |
| [`VerificationCase`](#verificationcase) | A planned check of specified requirements or design properties, with method and acceptance criteria. | [API](../sysml-api/assurance/verification_validation/memo_assurance.md#verificationcase) |
| [`ValidationCase`](#validationcase) | A planned assessment of user needs or intended use in a stated clinical context. | [API](../sysml-api/assurance/verification_validation/memo_assurance.md#validationcase) |
| [`TestWorkflow`](#testworkflow) | A test suite or verification module organized around functional flows and categorized by `TestCategoryKind` and `TestLevelKind`. | [API](../sysml-api/assurance/verification_validation/memo_assurance.md#testworkflow) |
| [`TestScenario`](#testscenario) | An executable nominal or fault-injection test scenario whose steps exercise product functions (`ExercisesFunction`). | [API](../sysml-api/assurance/verification_validation/memo_assurance.md#testscenario) |
| [`TestStep`](#teststep) | A reusable protocol action with an expected result and referenced test item. | [API](../sysml-api/assurance/verification_validation/memo_assurance.md#teststep) |

### Execution results

| Element | Description | Declaration |
| --- | --- | --- |
| [`TestRun`](#testrun) | Evidence from one verification execution, including verdict, tested item, configuration and observations. | [API](../sysml-api/assurance/verification_validation/memo_assurance.md#testrun) |
| [`MeasuredValue`](#measuredvalue) | A measured quantity paired with the criterion it assesses. | [API](../sysml-api/assurance/verification_validation/memo_assurance.md#measuredvalue) |

### Clinical evaluation

| Element | Description | Declaration |
| --- | --- | --- |
| [`ClinicalEvaluation`](#clinicalevaluation) | A record of evaluation stage, clinical data source and conclusion; its current base is MemoPart rather than MemoEvidence. | [API](../sysml-api/assurance/verification_validation/clinical_evaluation/memo_clinical_evaluation.md#clinicalevaluation) |

The [SysML reference](../sysml-api/index.md) also lists relationship definitions and enumeration values.
<!-- element-reference:end -->
