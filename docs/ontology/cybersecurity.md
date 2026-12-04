# Cybersecurity

<!-- layer-element-overview:start -->
[![All elements in the cybersecurity, grouped by purpose, with their SysML kinds and parent types.](../assets/ontology/elements-cybersecurity.svg){ .memo-presentation-graphic }](../assets/ontology/elements-cybersecurity.svg)

[How to read the diagrams](foundations/index.md#how-to-read-the-figures).

[Open the diagram](../assets/ontology/elements-cybersecurity.svg) · [Download the editable diagrams](../assets/ontology/layer-element-overviews.drawio)
<!-- layer-element-overview:end -->

<!-- element-reference:start -->
## Element reference

### Assets, exposure and trust

| Element | Description |
| --- | --- |
| [`CybersecurityAsset`](../sysml-api/assurance/cybersecurity/memo_cybersecurity.md#cybersecurityasset) | Information or a capability needing protection, with ownership and confidentiality, integrity and availability needs. |
| [`AttackSurface`](../sysml-api/assurance/cybersecurity/memo_cybersecurity.md#attacksurface) | An exposed entry point, its reachability and the expected authentication. |
| [`TrustBoundary`](../sysml-api/assurance/cybersecurity/memo_cybersecurity.md#trustboundary) | A boundary across which trust assumptions or access constraints change. |
| [`SecurityProperty`](../sysml-api/assurance/cybersecurity/memo_cybersecurity.md#securityproperty) | A property the security design is intended to preserve. |
| [`CybersecurityAssumption`](../sysml-api/assurance/cybersecurity/memo_cybersecurity.md#cybersecurityassumption) | A security premise with the context in which it is considered valid. |

### Threats and attack paths

| Element | Description |
| --- | --- |
| [`Threat`](../sysml-api/assurance/cybersecurity/memo_cybersecurity.md#threat) | A potential adverse action or circumstance, with its source, vector and preconditions. |
| [`Vulnerability`](../sysml-api/assurance/cybersecurity/memo_cybersecurity.md#vulnerability) | An exploitable weakness, with affected elements, discovery information and disposition. |
| [`ThreatActor`](../sysml-api/assurance/cybersecurity/memo_cybersecurity.md#threatactor) | An actor's capabilities and motivation relevant to an attack. |
| [`AttackTechnique`](../sysml-api/assurance/cybersecurity/memo_cybersecurity.md#attacktechnique) | A reusable attack technique or reference to an external technique catalog. |
| [`AttackPath`](../sysml-api/assurance/cybersecurity/memo_cybersecurity.md#attackpath) | An ordered operational scenario describing how an attack can proceed. |

### Consequences, requirements and controls

| Element | Description |
| --- | --- |
| [`CyberHazard`](../sysml-api/assurance/cybersecurity/memo_cybersecurity.md#cyberhazard) | A hazard with security-related safety, privacy or operational consequences. |
| [`CyberRisk`](../sysml-api/assurance/cybersecurity/memo_cybersecurity.md#cyberrisk) | A risk evaluation carrying security-specific estimation information such as exploitability and attack complexity. |
| [`SecurityRequirement`](../sysml-api/assurance/cybersecurity/memo_cybersecurity.md#securityrequirement) | A testable design obligation with a security objective. |
| [`CyberMitigation`](../sysml-api/assurance/cybersecurity/memo_cybersecurity.md#cybermitigation) | A risk control specialized for a security mechanism, hardening scope and verification expectation. |

### Assessment and ongoing response

| Element | Description |
| --- | --- |
| [`CyberRiskAssessment`](../sysml-api/assurance/cybersecurity/memo_cybersecurity.md#cyberriskassessment) | The scope and stage of an assessment relating assets, threats, weaknesses and risk evaluations. |
| [`SecurityAssessmentCase`](../sysml-api/assurance/cybersecurity/memo_cybersecurity.md#securityassessmentcase) | A planned assessment of a security claim, including its method and acceptance criteria. |
| [`SecurityFinding`](../sysml-api/assurance/cybersecurity/memo_cybersecurity.md#securityfinding) | An assessment observation with an affected weakness and status or disposition. |
| [`SecurityAssessmentReport`](../sysml-api/assurance/cybersecurity/memo_cybersecurity.md#securityassessmentreport) | A report of assessment scope and conclusions supported by cases and findings. |
| [`PostmarketProcess`](../sysml-api/assurance/cybersecurity/memo_cybersecurity.md#postmarketprocess) | A reusable process for monitoring and responding to post-release security findings. |

The [SysML API](../sysml-api/index.md) also lists relationship definitions and enumeration values.
<!-- element-reference:end -->

The cybersecurity model identifies protected assets, exposed interfaces, threats, vulnerabilities and security controls. Each assessment needs a defined system scope, configuration and operating context. For example, a vulnerability in an update package matters only if the affected version is present and the attack conditions are possible in that deployment.

For a connected monitor, protection can concern a stored reading, an update package or availability of an alerting service. A security event can also affect patient safety. Keep the security analysis connected to that consequence without merging the two claims into one record.


## Identify what is protected and exposed

<a id="cybersecurityasset"></a>

`CybersecurityAsset` records the protected information or capability, its owner and its confidentiality, integrity and availability needs. Its `holder` references the architecture elements that store, process or embody it. The asset is not a duplicate software component.

<a id="attacksurface"></a>

<a id="trustboundary"></a>

`AttackSurface` records an exposed entry point, who can reach it and the authentication expected. It explains the opportunity for interaction. `TrustBoundary` records where trust assumptions change, including crossing constraints. A boundary drawn around a diagram does not identify the actual crossing interfaces or protected assets.

<a id="securityproperty"></a>

<a id="cybersecurityassumption"></a>

`SecurityProperty` names a property the security design seeks to preserve. `CybersecurityAssumption` records a premise and its validity context. Connect both to the affected assessment. An assumption about network isolation, for example, must be revisited if the deployment changes.

## Distinguish the threat from the weakness

<a id="threat"></a>

<a id="vulnerability"></a>

For an update mechanism, distinguish substitution of an unauthorized package from the weakness that permits it. The substitution is a `Threat`; a missing origin check can be a `Vulnerability`. Record the threat's vector and preconditions, and identify the implementation affected by the weakness. Discovery information, CWE/CVE references and disposition belong to the vulnerability record. A CVSS score describes security severity, not the complete patient-safety consequence.

<a id="threatactor"></a>

<a id="attacktechnique"></a>

<a id="attackpath"></a>

`ThreatActor` describes the actor's capability and motivation. `AttackTechnique` represents a reusable technique or external framework entry. `AttackPath` is an operative scenario describing the ordered steps by which the attack can proceed. It can reuse techniques while preserving the context of this particular path.

```sysml
package condition_monitor_security {
    private import memo::*;

    part updateIntegrity : CybersecurityAsset;
    part substituteUpdate : Threat;
    item missingOriginCheck : Vulnerability;
    requirement authenticatedUpdate : SecurityRequirement {
        doc /* The monitor shall accept updates only from an authenticated source. */
    }

    connection : ThreatenedBy
        connect updateIntegrity to substituteUpdate;
    connection : Exploits
        connect substituteUpdate to missingOriginCheck;
    connection : DerivesCyberRequirement
        connect substituteUpdate to authenticatedUpdate;
}
```

The threat uses the weakness and drives a requirement. The architecture still needs an implementing control and evidence that the chosen mechanism meets the requirement.

## Evaluate consequences and controls

<a id="cyberhazard"></a>

<a id="cyberrisk"></a>

`CyberHazard` describes a hazard with security-related consequences, including safety, privacy and operational impacts. `CyberRisk` adds exploitability, attack complexity and other security estimation context to the shared risk evaluation. State how the security event contributes to patient harm or loss of essential performance when those claims apply.

<a id="cybermitigation"></a>

<a id="securityrequirement"></a>

`SecurityRequirement` is a testable requirement with a security objective. `DerivesCyberRequirement` connects its threat or risk driver. `CyberMitigation` specializes `RiskControlMeasure` for the security mechanism, hardening scope and verification expectation. Connect the mitigation to the actual implementation and assessment evidence.

Do not treat a security score as a patient-safety risk estimate. [Safety and risk](safety-risk.md) provides the causal and evaluation records for that argument. `ImpactsSafety` connects relevant security facts to it.

## Record assessment work and findings

<a id="cyberriskassessment"></a>

`CyberRiskAssessment` scopes the assessment and its stage. It relates the assets, threats, weaknesses and evaluations being considered. Keep the configuration and assumptions explicit so the assessment can be repeated for another release.

<a id="securityassessmentcase"></a>

<a id="securityfinding"></a>

<a id="securityassessmentreport"></a>

`SecurityAssessmentCase` specifies how a security claim will be assessed and its acceptance criteria. It is a plan, not the result. `SecurityFinding` records an observation, its affected weakness and its status or disposition. `SecurityAssessmentReport` records the scope and conclusion supported by the findings and cases.

The software inventory belongs to [Implementation](implementation.md#record-supplied-software-and-composition). Link a vulnerability or finding to the relevant `SBOMEntry` so its component and version remain identifiable. The entry's presence does not determine whether the weakness is exploitable in this design.

<a id="postmarketprocess"></a>

`PostmarketProcess` describes ongoing monitoring and response work. Its triggers and outputs connect post-release findings back to the affected assets and risks. Keep execution evidence separate from the reusable process definition.

The [cybersecurity API](../sysml-api/assurance/cybersecurity/memo_cybersecurity.md) gives exact properties, enum values and relationship ends. [Verification and validation](verification-validation.md) explains the distinction between an assessment plan and its execution evidence.
