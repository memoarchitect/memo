# Risk analysis extension

Use the Risk analysis extension when a project records essential performance, clinical adverse events, clinical study hazards or post-market signals beside its product risks. Hazards, harms, risks, controls and failure modes are already part of [Safety and risk](../safety-risk.md) and do not require it.

[Element reference and diagram](#element-reference)

## Import the extension

Use the public package `memo_extension_risk_analysis`. Its source is in `extensions/risk_analysis/src/`. Make the base ontology and this source available to your SysML compiler. It declares no dependency on another extension.

[![The skin irritation event maps to the product risk through RiskAnalysisMapsAdverseEvent.](../../assets/modeling/adverse-event.svg){ .memo-presentation-graphic }](../../assets/modeling/adverse-event.svg)

```sysml
package project_risk_analysis {
    private import memo::*;
    public import memo_extension_risk_analysis::*;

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
[![Risk analysis records, relationships and classification values](../../assets/ontology/elements-extension-risk-analysis.svg){ .memo-presentation-graphic }](../../assets/ontology/elements-extension-risk-analysis.svg)

[Open the diagram](../../assets/ontology/elements-extension-risk-analysis.svg) · [Download the editable diagrams](../../assets/ontology/extension-element-overviews.drawio)
<!-- layer-element-overview:end -->

### Risk analysis records

| Element | Description | Declaration |
| --- | --- | --- |
| <span id="riskanalysisessentialperformance"></span>[`RiskAnalysisEssentialPerformance`](#riskanalysisessentialperformance) | An assessment of whether losing or degrading a clinical function results in unacceptable risk. | [API](../../sysml-api/extensions/risk_analysis/src/extended/memo_extension_risk_analysis_extended.md#riskanalysisessentialperformance) |
| <span id="riskanalysisadverseevent"></span>[`RiskAnalysisAdverseEvent`](#riskanalysisadverseevent) | A clinical adverse event with its relatedness, severity, probability and evidence source. | [API](../../sysml-api/extensions/risk_analysis/src/extended/memo_extension_risk_analysis_extended.md#riskanalysisadverseevent) |
| <span id="riskanalysisclinicalstudyhazard"></span>[`RiskAnalysisClinicalStudyHazard`](#riskanalysisclinicalstudyhazard) | A hazard of a clinical investigation, with the study control and the difference from the commercial configuration. | [API](../../sysml-api/extensions/risk_analysis/src/extended/memo_extension_risk_analysis_extended.md#riskanalysisclinicalstudyhazard) |
| <span id="riskanalysispostmarketsignal"></span>[`RiskAnalysisPostMarketSignal`](#riskanalysispostmarketsignal) | A post-market feedback signal that compares an observed rating with the estimated one. | [API](../../sysml-api/extensions/risk_analysis/src/extended/memo_extension_risk_analysis_extended.md#riskanalysispostmarketsignal) |

### Relationships

| Element | Description | Declaration |
| --- | --- | --- |
| <span id="riskanalysismapsadverseevent"></span>[`RiskAnalysisMapsAdverseEvent`](#riskanalysismapsadverseevent) | Connects an adverse event to the product risk it bears on. | [API](../../sysml-api/extensions/risk_analysis/src/extended/memo_extension_risk_analysis_extended.md#riskanalysismapsadverseevent) |
| <span id="riskanalysismapsadverseeventmetadata"></span>[`RiskAnalysisMapsAdverseEventMetadata`](#riskanalysismapsadverseeventmetadata) | The user keyword for the adverse event mapping. | [API](../../sysml-api/extensions/risk_analysis/src/extended/memo_extension_risk_analysis_extended.md#riskanalysismapsadverseeventmetadata) |
| <span id="riskanalysiscorrespondstoharm"></span>[`RiskAnalysisCorrespondsToHarm`](#riskanalysiscorrespondstoharm) | Connects an adverse event to the matching harm in the risk library. | [API](../../sysml-api/extensions/risk_analysis/src/extended/memo_extension_risk_analysis_extended.md#riskanalysiscorrespondstoharm) |
| <span id="riskanalysiscorrespondstoharmmetadata"></span>[`RiskAnalysisCorrespondsToHarmMetadata`](#riskanalysiscorrespondstoharmmetadata) | The user keyword for the harm correspondence. | [API](../../sysml-api/extensions/risk_analysis/src/extended/memo_extension_risk_analysis_extended.md#riskanalysiscorrespondstoharmmetadata) |
| <span id="riskanalysisintroducesrisk"></span>[`RiskAnalysisIntroducesRisk`](#riskanalysisintroducesrisk) | Connects a risk control measure to a new risk that it introduces. | [API](../../sysml-api/extensions/risk_analysis/src/extended/memo_extension_risk_analysis_extended.md#riskanalysisintroducesrisk) |
| <span id="riskanalysisintroducesriskmetadata"></span>[`RiskAnalysisIntroducesRiskMetadata`](#riskanalysisintroducesriskmetadata) | The user keyword for a risk introduced by a control. | [API](../../sysml-api/extensions/risk_analysis/src/extended/memo_extension_risk_analysis_extended.md#riskanalysisintroducesriskmetadata) |

### Classification values

| Element | Description | Declaration |
| --- | --- | --- |
| <span id="riskanalysisrelatednesskind"></span>[`RiskAnalysisRelatednessKind`](#riskanalysisrelatednesskind) | What an adverse event is related to: the device, the procedure, both or unknown. | [API](../../sysml-api/extensions/risk_analysis/src/extended/memo_extension_risk_analysis_extended.md#riskanalysisrelatednesskind) |
| <span id="riskanalysissignalsourcekind"></span>[`RiskAnalysisSignalSourceKind`](#riskanalysissignalsourcekind) | Where a post-market signal comes from, such as a clinical study, a complaint or field service. | [API](../../sysml-api/extensions/risk_analysis/src/extended/memo_extension_risk_analysis_extended.md#riskanalysissignalsourcekind) |

The [SysML reference](../../sysml-api/index.md) lists each definition’s direct and inherited features, including its parent types.
<!-- element-reference:end -->
