# Cybersecurity

The cybersecurity model identifies protected assets, exposed interfaces, threats, vulnerabilities and security controls. Each assessment needs a defined system scope, configuration and operating context. For example, a vulnerability in an update package matters only if the affected version is present and the attack conditions are possible in that deployment.

For a connected monitor, protection can concern a stored reading, an update package or availability of an alerting service. A security event can also affect patient safety. Keep the security analysis connected to that consequence without merging the two claims into one record.

[Element reference and diagram](#element-reference)

## Identify what is protected and exposed

<a id="securityassessmentscope"></a>

`SecurityAssessmentScope` sets the boundary of an assessment. It names the system assessed, the units inside it that are looked at, and any part of the system the assessment leaves outside. A `SecurityAssessmentCase` refers to the scope it is planned for, so two cases on the same boundary share one element.

<a id="cybersecurityasset"></a>

`CybersecurityAsset` records the protected information or capability, its owner and its confidentiality, integrity and availability needs. Its `holder` references the architecture elements that store, process or embody it. The asset is not a duplicate software component. For protected information, `protectedItem` refers to the item the architecture already exchanges or stores, and `informationDomain` says whether it is application, security, maintenance or carrier information.

<a id="storedinformation"></a>

`StoredInformation` says that information is kept somewhere: `storedItem` names the item, `storedIn` names the part that keeps it, and `encryptedAtRest` says whether it is encrypted there. Leave `encryptedAtRest` unset while it is not known, because unset is not the same as no. An asset's `holder` may only process the information, so it does not say that something is stored.

<a id="attacksurface"></a>

<a id="trustboundary"></a>

`AttackSurface` records an exposed entry point, who can reach it and the authentication expected. It explains the opportunity for interaction. `exposedElement` names the ports or interfaces it is about, and `wireless` and `encrypted` record two facts an assessor asks first. `reachableBy` names the people, systems and threat actors that can reach it, and `reachableFrom` describes the place in words. `TrustBoundary` records where trust assumptions change, including crossing constraints. `enclosedElement` names the parts inside it, which share its controls; one part can be inside several boundaries. A boundary drawn around a diagram does not identify the actual crossing interfaces or protected assets.

<a id="securityproperty"></a>

<a id="cybersecurityassumption"></a>

`SecurityProperty` names a property the security design seeks to preserve. `CybersecurityAssumption` records a premise and its validity context. Connect both to the affected assessment. An assumption about network isolation, for example, must be revisited if the deployment changes.

### Find the attack surface in the architecture

The entry points of a system can be worked out from the architecture. MEMO Architect does so for a chosen system or for a `SecurityAssessmentScope`, and shows them on its Cybersecurity page:

- A port joined to a part outside the boundary is an entry point. The page names what it reaches.
- A port on an outer part with nothing joined to it is listed apart. It is a real opening, or a link the model does not have yet.
- A person or system in the context with no modeled interface is listed as a gap.
- A link to a part no system holds is listed as a link whose side is not known.

Ports joined by a binding are one way in, so they appear once. A functional exchange is not an entry point, because it does not say where the system is reached.

This list is a proposal and is never saved. What is saved is the decision on each entry point. An `AttackSurface` that names the port in `exposedElement` confirms it.

<a id="attacksurfaceexclusion"></a>

An `AttackSurfaceExclusion` dismisses it: `excludedElement` names one port or several, and `exclusionReason` says why they are not a way in, for example because a passive cable end carries no data. Where both name the same port, it is confirmed.

### Hand the assessment to another tool

MEMO Architect writes the units, links, information and controls of a scope as CSV tables, JSON or SysML, from its Cybersecurity page or from the command line. It also reads such tables back into a new SysML file. The files are a draft based on SPECTRA 1.0 beta 1, and make no claim of conformance. What the model does not state is left empty and listed with the export. [Mapping to SPECTRA](spectra-mapping.md) shows both commands and what fills each column.

The data flows are the flows of the model itself. A native flow between two ports, or the item that an interface carries, says what moves and from where to where. The metadata definition `SpectraFlowAssertion` adds what the architecture does not say: how sensitive the data is, whether it is encrypted on the way, and whether the receiver checks who sent it. Write it on a flow, on an interface, or on the interface definition when every link of that type is the same. The flow's own fact counts first. A fact that nobody stated stays unknown; it is not read as no.

The mapping is data in this ontology, in the rendering package. An `ExchangeField` says what in MEMO fills a column, and an `ExchangeTerm` says which word stands for a kind or a value. Another word is another `ExchangeTerm`, not a change to the application.

## Distinguish the threat from the weakness

<a id="threat"></a>

<a id="vulnerability"></a>

For an update mechanism, distinguish substitution of an unauthorized package from the weakness that permits it. The substitution is a `Threat`; a missing origin check can be a `Vulnerability`. Record the threat's vector and preconditions, and identify the implementation affected by the weakness. Discovery information and the CWE and CVE references belong to the vulnerability record. A weakness in the product's own code has no CVE. A CVSS score describes security severity, not the complete patient-safety consequence.

`Threat.threatCategory` holds one or more categories. The first six are those of STRIDE, and MEMO adds two:

| Category | The threat |
| --- | --- |
| `spoofing` | Someone or something passes for another. |
| `tampering` | Data, software or hardware is changed without permission. |
| `repudiation` | An action cannot be traced to who did it. |
| `informationDisclosure` | Information reaches someone who should not have it. |
| `denialOfService` | A service is not available when it is needed. |
| `elevationOfPrivilege` | Someone gains rights they were not given. |
| `privacyLoss` | A person's private data is exposed or misused. |
| `supplyChain` | The threat arrives with a supplied part, tool or service. |

Give a threat every category it belongs to, such as `(ThreatCategoryKind::spoofing, ThreatCategoryKind::tampering)`.

<a id="threatactor"></a>

<a id="attacktechnique"></a>

<a id="attackpath"></a>

`ThreatActor` describes the actor's capability and motivation. `AttackTechnique` represents a reusable technique or external framework entry. `AttackPath` is an operative scenario describing the ordered steps by which the attack can proceed. It can reuse techniques while preserving the context of this particular path.

[![The substitution threat exploits the missing origin check and drives the authenticated update requirement.](../assets/modeling/update-threat.svg){ .memo-presentation-graphic }](../assets/modeling/update-threat.svg)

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

`SecurityRequirement` is a testable requirement with a security objective. `DerivesCyberRequirement` connects its threat or risk driver. `CyberMitigation` specializes `RiskControlMeasure` for the security mechanism, hardening scope and verification expectation. `protectedElement` names the parts it protects, and `controlCatalog` with `controlReference` identifies the control in a published catalog. Connect the mitigation to the actual implementation and assessment evidence.

Do not treat a security score as a patient-safety risk estimate. [Safety and risk](safety-risk.md) provides the causal and evaluation records for that argument. `ImpactsSafety` connects relevant security facts to it.

## Record assessment work and findings

<a id="cyberriskassessment"></a>

`CyberRiskAssessment` scopes the assessment and its stage. It relates the assets, threats, weaknesses and evaluations being considered. Keep the configuration and assumptions explicit so the assessment can be repeated for another release.

<a id="vulnerabilityassessment"></a>

`VulnerabilityAssessment` answers one question: can this vulnerability be exploited in this software, in this system? `AssessesVulnerability` and `AssessesSoftware` name the first two, and `ScopedTo` the system. The vulnerability stays one element, however many systems it is judged for. Its `exploitabilityStatus` is one of the four statuses of VEX (Vulnerability Exploitability eXchange):

| Status | State with it |
| --- | --- |
| `underInvestigation` | Who is looking at it, in `assessor` |
| `notAffected` | A `notAffectedReason`, or why in `decisionStatement` |
| `affected` | What is done about it, in `decisionStatement` |
| `fixed` | The version with the fix, in `fixedInVersion` |

A decision is kept as it was made. When it changes, add an assessment that names the previous one in `earlierAssessment`.

[![The assessment concerns one weakness and revision 1.0.2 of the library. Its verdict applies to that combination.](../assets/modeling/vulnerability-scope.svg){ .memo-presentation-graphic }](../assets/modeling/vulnerability-scope.svg)

```sysml
package condition_monitor_triage {
    private import memo::*;

    part tlsLibraryV1 : SOUPVersion {
        attribute :>> revision = "1.0.2";
    }
    item certificateCheckBypass : Vulnerability {
        attribute :>> cveReference = "CVE-0000-0001";
        attribute :>> cweReference = "CWE-295";
        ref :>> affectedElement = tlsLibraryV1;
    }
    part notReachable : VulnerabilityAssessment {
        attribute :>> exploitabilityStatus = ExploitabilityStatusKind::notAffected;
        attribute :>> notAffectedReason = NotAffectedReasonKind::vulnerableCodeNotInExecutePath;
        attribute :>> assessor = "Security engineer";
        attribute :>> assessmentDate = "2026-03-02";
    }

    connection : AssessesVulnerability connect notReachable to certificateCheckBypass;
    connection : AssessesSoftware connect notReachable to tlsLibraryV1;
}
```

<a id="securityassessmentcase"></a>

<a id="securityfinding"></a>

<a id="securityassessmentreport"></a>

`SecurityAssessmentCase` specifies how a security claim will be assessed and its acceptance criteria. It is a plan, not the result. `SecurityFinding` records an observation, its affected weakness and its status or disposition. `SecurityAssessmentReport` records the scope and conclusion supported by the findings and cases.

The software inventory belongs to [Implementation](implementation.md#record-supplied-software-and-composition). Name the relevant `SBOMEntry` or `SOUPVersion` in the vulnerability's `affectedElement` so its component and version remain identifiable. The entry's presence does not determine whether the weakness is exploitable in this design.

<a id="postmarketprocess"></a>

`PostmarketProcess` describes ongoing monitoring and response work. Its triggers and outputs connect post-release findings back to the affected assets and risks. Keep execution evidence separate from the reusable process definition.

## How this layer relates to SPECTRA

SPECTRA is an Object Management Group specification for describing, in a system model, what a cybersecurity assessment starts from. This layer is based on its ideas. SPECTRA describes the system and leaves threats, weaknesses and risks to the assessment; MEMO models both, so its threat and risk elements have no counterpart there.

| What an assessment needs to know | Where MEMO records it |
| --- | --- |
| What is assessed, and what is outside | `SecurityAssessmentScope` |
| Functions, components, ports and exchanges | The architecture layers, unchanged |
| Information and its protection needs | `CybersecurityAsset`, with `protectedItem` and `informationDomain` |
| Supplied software and its identifiers | `SBOMEntry`, with `cpe` |
| Controls already in place | `CyberMitigation`, with its catalog reference and `protectedElement` |
| Where the system can be reached | `AttackSurface`, and the entry points worked out from the ports |

[Mapping to SPECTRA](spectra-mapping.md) gives the full mapping, column by column.

The [cybersecurity API](../sysml-api/assurance/cybersecurity/memo_cybersecurity.md) gives exact properties, enum values and relationship ends. [Verification and validation](verification-validation.md) explains the distinction between an assessment plan and its execution evidence.

<!-- element-reference:start -->
## Element reference

<!-- layer-element-overview:start -->
[![All elements in the cybersecurity, grouped by purpose, with their SysML kinds and parent types.](../assets/ontology/elements-cybersecurity.svg){ .memo-presentation-graphic }](../assets/ontology/elements-cybersecurity.svg)

[How to read the diagrams](foundations/index.md#how-to-read-the-figures).

[Open the diagram](../assets/ontology/elements-cybersecurity.svg) · [Download the editable diagrams](../assets/ontology/layer-element-overviews.drawio)
<!-- layer-element-overview:end -->

### Assets, exposure and trust

| Element | Description | Declaration |
| --- | --- | --- |
| [`CybersecurityAsset`](#cybersecurityasset) | Information or a capability needing protection, with ownership and confidentiality, integrity and availability needs. | [API](../sysml-api/assurance/cybersecurity/memo_cybersecurity.md#cybersecurityasset) |
| [`SecurityAssessmentScope`](#securityassessmentscope) | The system an assessment covers, the units it looks at and what it leaves outside. | [API](../sysml-api/assurance/cybersecurity/memo_cybersecurity.md#securityassessmentscope) |
| [`StoredInformation`](#storedinformation) | Information kept in a part of the system, and whether it is encrypted there. | [API](../sysml-api/assurance/cybersecurity/memo_cybersecurity.md#storedinformation) |
| [`AttackSurface`](#attacksurface) | An exposed entry point, its reachability and the expected authentication. | [API](../sysml-api/assurance/cybersecurity/memo_cybersecurity.md#attacksurface) |
| [`AttackSurfaceExclusion`](#attacksurfaceexclusion) | A place left open that is not a way in, with the reason. | [API](../sysml-api/assurance/cybersecurity/memo_cybersecurity.md#attacksurfaceexclusion) |
| [`TrustBoundary`](#trustboundary) | A boundary across which trust assumptions or access constraints change. | [API](../sysml-api/assurance/cybersecurity/memo_cybersecurity.md#trustboundary) |
| [`SecurityProperty`](#securityproperty) | A property the security design is intended to preserve. | [API](../sysml-api/assurance/cybersecurity/memo_cybersecurity.md#securityproperty) |
| [`CybersecurityAssumption`](#cybersecurityassumption) | A security premise with the context in which it is considered valid. | [API](../sysml-api/assurance/cybersecurity/memo_cybersecurity.md#cybersecurityassumption) |

### Threats and attack paths

| Element | Description | Declaration |
| --- | --- | --- |
| [`Threat`](#threat) | A potential adverse action or circumstance, with its source, vector and preconditions. | [API](../sysml-api/assurance/cybersecurity/memo_cybersecurity.md#threat) |
| [`Vulnerability`](#vulnerability) | An exploitable weakness, with the elements and software versions it is in, its published identifiers and its CVSS rating. | [API](../sysml-api/assurance/cybersecurity/memo_cybersecurity.md#vulnerability) |
| [`ThreatActor`](#threatactor) | An actor's capabilities and motivation relevant to an attack. | [API](../sysml-api/assurance/cybersecurity/memo_cybersecurity.md#threatactor) |
| [`AttackTechnique`](#attacktechnique) | A reusable attack technique or reference to an external technique catalog. | [API](../sysml-api/assurance/cybersecurity/memo_cybersecurity.md#attacktechnique) |
| [`AttackPath`](#attackpath) | An ordered operational scenario describing how an attack can proceed. | [API](../sysml-api/assurance/cybersecurity/memo_cybersecurity.md#attackpath) |

### Consequences, requirements and controls

| Element | Description | Declaration |
| --- | --- | --- |
| [`CyberHazard`](#cyberhazard) | A hazard with security-related safety, privacy or operational consequences. | [API](../sysml-api/assurance/cybersecurity/memo_cybersecurity.md#cyberhazard) |
| [`CyberRisk`](#cyberrisk) | A risk evaluation carrying security-specific estimation information such as exploitability and attack complexity. | [API](../sysml-api/assurance/cybersecurity/memo_cybersecurity.md#cyberrisk) |
| [`SecurityRequirement`](#securityrequirement) | A testable design obligation with a security objective. | [API](../sysml-api/assurance/cybersecurity/memo_cybersecurity.md#securityrequirement) |
| [`CyberMitigation`](#cybermitigation) | A risk control specialized for a security mechanism, hardening scope and verification expectation. | [API](../sysml-api/assurance/cybersecurity/memo_cybersecurity.md#cybermitigation) |

### Assessment and ongoing response

| Element | Description | Declaration |
| --- | --- | --- |
| [`CyberRiskAssessment`](#cyberriskassessment) | The scope and stage of an assessment relating assets, threats, weaknesses and risk evaluations. | [API](../sysml-api/assurance/cybersecurity/memo_cybersecurity.md#cyberriskassessment) |
| [`VulnerabilityAssessment`](#vulnerabilityassessment) | One decision on whether a vulnerability can be exploited in one software version and system. | [API](../sysml-api/assurance/cybersecurity/memo_cybersecurity.md#vulnerabilityassessment) |
| [`SecurityAssessmentCase`](#securityassessmentcase) | A planned assessment of a security claim, including its method and acceptance criteria. | [API](../sysml-api/assurance/cybersecurity/memo_cybersecurity.md#securityassessmentcase) |
| [`SecurityFinding`](#securityfinding) | An assessment observation with an affected weakness and status or disposition. | [API](../sysml-api/assurance/cybersecurity/memo_cybersecurity.md#securityfinding) |
| [`SecurityAssessmentReport`](#securityassessmentreport) | A report of assessment scope and conclusions supported by cases and findings. | [API](../sysml-api/assurance/cybersecurity/memo_cybersecurity.md#securityassessmentreport) |
| [`PostmarketProcess`](#postmarketprocess) | A reusable process for monitoring and responding to post-release security findings. | [API](../sysml-api/assurance/cybersecurity/memo_cybersecurity.md#postmarketprocess) |

The [SysML reference](../sysml-api/index.md) also lists relationship definitions and enumeration values.
<!-- element-reference:end -->
