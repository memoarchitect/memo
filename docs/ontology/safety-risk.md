# Safety and risk

The safety and risk model describes hazards, the circumstances in which people can be exposed, and the resulting harm. It records probability and severity estimates, risk controls and residual-risk evaluations as separate elements. Their relationships identify which circumstances an estimate concerns and which risks a control is intended to reduce.

For a condition monitor, an inaccurate indication can contribute to delayed treatment. The analysis must explain the failure or use context, who could be exposed, the possible harm and the basis for the probability and severity estimates. A control is then linked to the design that implements it and the evidence supporting its effectiveness.

[Element reference and diagram](#element-reference)

## Describe the causal chain before estimating risk

<a id="safetyrelatedcharacteristic"></a>

`SafetyRelatedCharacteristic` identifies a characteristic that can influence safety. It provides an input to analysis, not a completed hazard or risk evaluation. Connect it to the affected safety elements through `ImpactsSafety`.

<a id="hazardcause"></a>

<a id="hazard"></a>

<a id="sequenceofevents"></a>

Describe how the unsafe condition could arise before assigning a risk score. `HazardCause` records an initiating or contributing factor. `Hazard` identifies the potential source of harm, and `SequenceOfEvents` describes how events can lead to exposure. Their relationships preserve the explanation behind the risk estimate.

<a id="hazardoussituation"></a>

<a id="harm"></a>

`HazardousSituation` records the circumstances in which people are exposed, including operating conditions and exposed persons. `Harm` records the possible injury or damage, its severity and reversibility. A hazard is not itself an injury, and a hazardous situation is not a probability estimate detached from its context.

[![The missed condition can delay treatment and lead to injury. The control and estimate both refer to the hazard.](../assets/modeling/monitor-risk.svg){ .memo-presentation-graphic }](../assets/modeling/monitor-risk.svg)

```sysml
package condition_monitor_risk {
    private import memo::*;

    item missedCondition : Hazard;
    item treatmentDelayed : HazardousSituation;
    item patientInjury : Harm;
    part missedConditionRisk : Risk;
    part repeatIndication : RiskControlMeasure;

    connection : TracesRisk
        connect missedCondition to treatmentDelayed;
    connection : LeadsToHarm
        connect treatmentDelayed to patientInjury;
    connection : EstimatedFor
        connect missedConditionRisk to missedCondition;
    connection : Mitigates
        connect repeatIndication to missedCondition;
}
```

This records the chain and the risk/control associations. It does not supply the evidence needed to accept the estimates or claim that repeated indication is effective.

## Estimate and evaluate the risk

<a id="risk"></a>

`Risk` records probability, severity, risk level and acceptability for an `analysisContext`. State the `estimationBasis`. The same hazard can need different evaluations when the exposed people, operating conditions or controls differ.

<a id="riskmatrix"></a>

`RiskMatrix` describes the classification and acceptance scheme. It gives the register a common basis. It does not calculate the estimate for an individual hazardous situation.

<a id="riskitem"></a>

`RiskItem` is the abstract item family behind hazards and much of the analysis content. `Risk` is a structural evaluation record derived from `RiskDriver`. This difference matters when writing item and part declarations or choosing relationship ends.

## Connect controls to implementation and residual evaluation

<a id="riskcontrolmeasure"></a>

`RiskControlMeasure` states a measure intended to reduce risk. `Mitigates` identifies what it reduces. `ControlImplementedBy` identifies the design element implementing it. A verification case and evidence must support the effectiveness claim; the implementation link alone does not establish it.

<a id="residualrisk"></a>

After controls, the model can record residual estimates on the original risk. Use a separate `ResidualRisk` when the remaining-risk evaluation needs its own identity and traceability. Keep the evaluation connected to the risk and controls that explain it.

<a id="benefit"></a>

<a id="overallresidualriskevaluation"></a>

`Benefit` records a positive effect considered in a benefit-risk evaluation. `WeighedAgainst` connects that benefit to the risk being evaluated. `OverallResidualRiskEvaluation` records the conclusion and basis for the combined residual risk. It does not replace the individual evaluations.

<a id="fmea"></a>

## Use FMEA to examine failure consequences

<a id="fmeaworksheet"></a>

<a id="failuremode"></a>

<a id="failureeffect"></a>

An FMEA starts from an element and examines how it can fail and what follows. For a sensor, distinguish a loss of output from an incorrect output: their effects and detection methods can differ. `FMEAWorksheet` records the scope, basis, revision and reviewer. `FailureMode` records each failure and its scoring values. Use `FailureEffect` when a consequence needs its own identity and links.

<a id="failurecause"></a>

`FailureCause` explains why the failure can occur. `Causes` connects cause and consequence, with `causeKind` distinguishing the intended causal meaning. `HasFailureMode` connects the analysis to the design element being examined.

<a id="detectionmethod"></a>

<a id="fmeaaction"></a>

`DetectionMethod` describes how a failure is detected and the stated confidence. `FMEAAction` records the response to a finding, including responsibility and target completion. A revised RPN is a scoring record; it is not evidence that the action is complete or that the remaining risk is acceptable.

## Use fault trees and HAZOP for different questions

<a id="faulttree"></a>

<a id="faulttreenode"></a>

A fault tree works backward from a top event, such as loss of an indication, to the combinations of events that could produce it. `FaultTree` records the analysis and `FaultTreeNode` represents events and gates. `eventKind` and `gateKind` distinguish their roles. Record the basis of probabilities, rates and exposure times; `kValue` and `nValue` apply only to gate forms that use them.

<a id="minimalcutset"></a>

`MinimalCutSet` records a minimal combination sufficient for the top event, with its order, probability and event summary. The existence of a cut-set record does not show that a solver calculated or checked it.

<a id="hazopstudy"></a>

<a id="hazopnode"></a>

<a id="hazopdeviation"></a>

`HAZOPStudy` records the process, scope and review team. `HAZOPNode` identifies a selected location and its design intent. `HAZOPDeviation` combines a guide word and parameter with causes, consequences, safeguards and recommendations. Connect significant findings into the same hazard and risk chain rather than maintain a disconnected analysis.

<a id="postmarketsurveillance"></a>

`PostMarketSurveillance` records the monitoring source, kind and reporting obligation after release. Use new evidence to revisit the affected risks and controls. A surveillance record should preserve the context needed to interpret the finding.

<a id="faulttreeevent"></a>

<a id="faulttreegate"></a>

<a id="assuranceboundary"></a>

[Logical](logical.md) explains isolation and fault containment. [Cybersecurity](cybersecurity.md) explains trust boundaries. Refer to those design elements when an analysis relies on separation or protection.

The [safety-risk API](../sysml-api/assurance/safety_risk/memo_risk.md) records exact declarations. [Verification and validation](verification-validation.md) explains the plans and evidence used to assess control effectiveness.

### ReasonablyForeseeableMisuse

Record the use outside the intended purpose in `misuseContext`, and explain in `foreseeableBasis` why it can reasonably be anticipated. `affectedUseContext` identifies the setting concerned. This record describes the misuse; the hazard sequence and risk assessment describe its possible consequences.

## Record clinical adverse events

A clinical adverse event is a `RiskAnalysisAdverseEvent`. `RiskAnalysisMapsAdverseEvent` connects it to the product risk it bears on.

[![The skin irritation event maps to the product risk through RiskAnalysisMapsAdverseEvent.](../assets/modeling/adverse-event.svg){ .memo-presentation-graphic }](../assets/modeling/adverse-event.svg)

```sysml
package project_risk_analysis {
    private import memo::*;

    part skinIrritation : RiskAnalysisAdverseEvent {
        attribute :>> relatedness = RiskAnalysisRelatednessKind::device;
        attribute :>> evidenceSource = "Clinical literature review";
    }
    part irritationRisk : Risk;
    connection : RiskAnalysisMapsAdverseEvent connect skinIrritation to irritationRisk;
}
```

<!-- element-reference:start -->
## Element reference

<!-- layer-element-overview:start -->
[![All elements in the safety and risk, grouped by purpose, with their SysML kinds and parent types.](../assets/ontology/elements-safety-risk.svg){ .memo-presentation-graphic }](../assets/ontology/elements-safety-risk.svg)

[How to read the diagrams](foundations/index.md#how-to-read-the-figures).

[Open the diagram](../assets/ontology/elements-safety-risk.svg) · [Download the editable diagrams](../assets/ontology/layer-element-overviews.drawio)
<!-- layer-element-overview:end -->

### Analysis inputs and hazardous sequences

| Element | Description | Declaration |
| --- | --- | --- |
| [`RiskItem`](#riskitem) | The abstract item family for hazards and related safety-analysis content. | [API](../sysml-api/assurance/safety_risk/memo_risk.md#riskitem) |
| [`SafetyRelatedCharacteristic`](#safetyrelatedcharacteristic) | A device characteristic that can influence safety and needs consideration in risk analysis. | [API](../sysml-api/assurance/safety_risk/memo_risk.md#safetyrelatedcharacteristic) |
| [`ReasonablyForeseeableMisuse`](#reasonablyforeseeablemisuse) | Use outside the intended purpose that can reasonably be anticipated. | [API](../sysml-api/assurance/safety_risk/memo_risk.md#reasonablyforeseeablemisuse) |
| [`HazardCause`](#hazardcause) | An initiating or contributing factor in a hazardous sequence. | [API](../sysml-api/assurance/safety_risk/memo_risk.md#hazardcause) |
| [`Hazard`](#hazard) | A potential source of harm. | [API](../sysml-api/assurance/safety_risk/memo_risk.md#hazard) |
| [`SequenceOfEvents`](#sequenceofevents) | Events or contributing factors leading toward exposure to a hazard. | [API](../sysml-api/assurance/safety_risk/memo_risk.md#sequenceofevents) |
| [`HazardousSituation`](#hazardoussituation) | Circumstances in which people are exposed to a hazard. | [API](../sysml-api/assurance/safety_risk/memo_risk.md#hazardoussituation) |
| [`Harm`](#harm) | A possible injury or damage, including its severity and reversibility. | [API](../sysml-api/assurance/safety_risk/memo_risk.md#harm) |

### Risk estimation and evaluation

| Element | Description | Declaration |
| --- | --- | --- |
| <span id="riskdriver"></span>[`RiskDriver`](#riskdriver) | A requirement-source family specialized by risk-related elements such as risks and threats. | [API](../sysml-api/assurance/safety_risk/memo_risk.md#riskdriver) |
| [`Risk`](#risk) | An estimate of probability, severity, risk level and acceptability for an analysis context. | [API](../sysml-api/assurance/safety_risk/memo_risk.md#risk) |
| [`RiskMatrix`](#riskmatrix) | The classification scheme and acceptance basis used to evaluate risk estimates. | [API](../sysml-api/assurance/safety_risk/memo_risk.md#riskmatrix) |
| [`ResidualRisk`](#residualrisk) | A separately identified evaluation of risk remaining after controls. | [API](../sysml-api/assurance/safety_risk/memo_risk.md#residualrisk) |
| [`Benefit`](#benefit) | A positive effect considered in a benefit-risk evaluation. | [API](../sysml-api/assurance/safety_risk/memo_risk.md#benefit) |
| [`OverallResidualRiskEvaluation`](#overallresidualriskevaluation) | The conclusion and basis for evaluating the combined residual risk. | [API](../sysml-api/assurance/safety_risk/memo_risk.md#overallresidualriskevaluation) |

### Controls and monitoring

| Element | Description | Declaration |
| --- | --- | --- |
| [`RiskControlMeasure`](#riskcontrolmeasure) | A measure intended to reduce the probability or severity of harm, linked to implementation and assessment. | [API](../sysml-api/assurance/safety_risk/memo_risk.md#riskcontrolmeasure) |
| [`PostMarketSurveillance`](#postmarketsurveillance) | A record of a post-release monitoring source, kind and reporting obligation. | [API](../sysml-api/assurance/safety_risk/postmarket_surveillance/memo_postmarket_surveillance.md#postmarketsurveillance) |

### Failure modes and effects analysis

| Element | Description | Declaration |
| --- | --- | --- |
| [`FMEAWorksheet`](#fmeaworksheet) | The scope, basis, revision and review information for an FMEA. | [API](../sysml-api/assurance/safety_risk/analysis/memo_fmea.md#fmeaworksheet) |
| [`FailureMode`](#failuremode) | A way in which an analyzed element can fail. | [API](../sysml-api/assurance/safety_risk/analysis/memo_fmea.md#failuremode) |
| [`FailureCause`](#failurecause) | A reason or mechanism by which a failure can occur. | [API](../sysml-api/assurance/safety_risk/analysis/memo_fmea.md#failurecause) |
| [`FailureEffect`](#failureeffect) | A separately identified consequence of a failure. | [API](../sysml-api/assurance/safety_risk/analysis/memo_fmea.md#failureeffect) |
| [`DetectionMethod`](#detectionmethod) | A method for detecting a failure, with stated detection confidence. | [API](../sysml-api/assurance/safety_risk/analysis/memo_fmea.md#detectionmethod) |
| [`FMEAAction`](#fmeaaction) | An action responding to an FMEA finding, with responsibility and target completion. | [API](../sysml-api/assurance/safety_risk/analysis/memo_fmea.md#fmeaaction) |

### Fault-tree analysis

| Element | Description | Declaration |
| --- | --- | --- |
| [`FaultTree`](#faulttree) | An analysis starting from a top event and recording combinations that can produce it. | [API](../sysml-api/assurance/safety_risk/analysis/memo_fmea.md#faulttree) |
| [`FaultTreeNode`](#faulttreenode) | An event or gate in a fault tree, classified by its event and gate kinds. | [API](../sysml-api/assurance/safety_risk/analysis/memo_fmea.md#faulttreenode) |
| [`MinimalCutSet`](#minimalcutset) | A minimal combination of events sufficient to produce the top event. | [API](../sysml-api/assurance/safety_risk/analysis/memo_fmea.md#minimalcutset) |

### Hazard and operability analysis

| Element | Description | Declaration |
| --- | --- | --- |
| [`HAZOPStudy`](#hazopstudy) | The process, scope and review-team record for a HAZOP study. | [API](../sysml-api/assurance/safety_risk/analysis/memo_fmea.md#hazopstudy) |
| [`HAZOPNode`](#hazopnode) | A selected study location with its design intent. | [API](../sysml-api/assurance/safety_risk/analysis/memo_fmea.md#hazopnode) |
| [`HAZOPDeviation`](#hazopdeviation) | A guide-word and parameter deviation with causes, consequences, safeguards and recommendations. | [API](../sysml-api/assurance/safety_risk/analysis/memo_fmea.md#hazopdeviation) |

### Essential performance, clinical events and post-market signals

| Element | Description | Declaration |
| --- | --- | --- |
| <span id="riskanalysisessentialperformance"></span>[`RiskAnalysisEssentialPerformance`](#riskanalysisessentialperformance) | An assessment of whether losing or degrading a clinical function results in unacceptable risk. | [API](../sysml-api/assurance/safety_risk/extended/memo_risk_extended.md#riskanalysisessentialperformance) |
| <span id="riskanalysisadverseevent"></span>[`RiskAnalysisAdverseEvent`](#riskanalysisadverseevent) | A clinical adverse event with its relatedness, severity, probability and evidence source. | [API](../sysml-api/assurance/safety_risk/extended/memo_risk_extended.md#riskanalysisadverseevent) |
| <span id="riskanalysisclinicalstudyhazard"></span>[`RiskAnalysisClinicalStudyHazard`](#riskanalysisclinicalstudyhazard) | A hazard of a clinical investigation, with the study control and the difference from the commercial configuration. | [API](../sysml-api/assurance/safety_risk/extended/memo_risk_extended.md#riskanalysisclinicalstudyhazard) |
| <span id="riskanalysispostmarketsignal"></span>[`RiskAnalysisPostMarketSignal`](#riskanalysispostmarketsignal) | A post-market feedback signal that compares an observed rating with the estimated one. | [API](../sysml-api/assurance/safety_risk/extended/memo_risk_extended.md#riskanalysispostmarketsignal) |

The [SysML reference](../sysml-api/index.md) also lists relationship definitions and enumeration values.
<!-- element-reference:end -->
