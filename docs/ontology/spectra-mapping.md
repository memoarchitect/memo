# Mapping to SPECTRA

SPECTRA is an Object Management Group specification for describing what a cybersecurity assessment starts from. MEMO does not have a second set of SPECTRA elements. The same systems, interfaces, flows and assets serve both, and this page says which MEMO element fills each SPECTRA column.

The mapping is based on SPECTRA 1.0 beta 1. It is a draft and makes no claim of conformance. It is data in the ontology: `ExchangeField` says what fills a column, and `ExchangeTerm` says which word stands for a kind or a value. The export, the import and the tables below all read it, so a change to the mapping is a change in one place.

## Export and import

The commands are part of MEMO Architect. Run them in the folder of your project.

```bash
memo-architect export spectra --of assessmentScope --output assessment.zip
```

`--of` names a `SecurityAssessmentScope` or a system. You can leave it out when the model has only one. `--format` is `csv` (one ZIP file of tables), `json` or `sysml`. The command lists what the model does not state. It fills no gap with a guess.

```bash
memo-architect import spectra assessment.zip --output model/imported.sysml
```

The import reads a ZIP file or a folder of CSV files, or a JSON file that MEMO wrote. It writes one new SysML file with MEMO elements, and it never changes a file that is there. The file is written only when it compiles with your project. Use `--dry-run` to see the result first.

After an import, read the report:

- **Already in the model.** An element with the same name is referred to, and not declared again. What the file says about it is neither compared with the model nor imported.
- **Not imported.** Rows and values that have no place in MEMO, or that contradict each other.
- **Not part of the format.** Files and columns that the mapping does not know.

### What does not come back

- The CSV tables have no place for entry points, threats and vulnerabilities. Use JSON to keep them.
- The format does not say which unit performs a function. An import allocates each function to the system as a whole.
- An import does not carry over the decisions of your team on entry points and vulnerabilities.
- The JSON file has the same tables as the CSV files, but its form is MEMO's own. This version of SPECTRA publishes no JSON form, so JSON from other tools cannot be read.
- SPECTRA files in SysML or XMI cannot be imported.

## Tables and columns

A column marked "added by MEMO" is not part of the format. It is the last in its table, and keeps a fact that the format has no column for.

<!-- exchange-mapping:start -->
### Sections

An import makes each row a `System`, unless the row says something more exact.

| Column | Stated in MEMO by | How it is filled |
| --- | --- | --- |
| `Name` | `System` | A system of the assessed system of systems that holds an exported unit. |
| `Purpose` | `MemoIdentity.shortDescription` | The element's documentation, else its short description. |
| `isInternal` | Worked out | Yes when the section is inside the assessed system. |
| `Notes` | Nothing | Left empty. Nothing to add. |

### Subsystems

An import makes each row a `Subsystem`, unless the row says something more exact.

| Column | Stated in MEMO by | How it is filled |
| --- | --- | --- |
| `Name` | `Subsystem` | A subsystem that holds an exported unit. |
| `Purpose` | `MemoIdentity.shortDescription` | The element's documentation, else its short description. |
| `isInternal` | Worked out | Yes when the subsystem is inside the assessed system. |
| `Notes` | Nothing | Left empty. Nothing to add. |

### Units

An import makes each row a `LogicalComponent`, unless the row says something more exact.

| Column | Stated in MEMO by | How it is filled |
| --- | --- | --- |
| `Name` | `SecurityAssessmentScope.assessedUnit`, `MemoPart` | The units the scope names, and every other part that a link joins to them. Without a scope, the outermost parts. |
| `Purpose` | `MemoIdentity.shortDescription` | The element's documentation, else its short description. |
| `Replication` | Nothing | Left empty. The multiplicity of a part is not read yet. |
| `Section` | `System` | The system that holds the unit, in a system of systems. |
| `Subsystem` | `Subsystem` | The subsystem that holds the unit. |
| `isInternal` | `SecurityAssessmentScope.assessedSystem`, `SecurityAssessmentScope.outsideElement` | Yes when the unit is inside the assessed system. |
| `isBoundary` | Worked out | Yes when a link of the unit crosses the edge of the system. |
| `isRedundant` | Nothing | Left empty. MEMO states redundancy for a channel of the architecture, not as yes or no for a unit. |
| `Parent` | Nothing | Left empty. A unit is assessed as a whole, so its own parts are artifacts, not units. |
| `Domain` | Nothing | Left empty. MEMO states a domain for information, not for this. |
| `Characteristics` | Nothing | Left empty. MEMO has no element that states physical characteristics in these words. |
| `Traits` | `MemoPart`, `CyberMitigation.cyberControlKind`, `ControlImplementedBy` | The word for the unit's kind or role, and for each control the unit carries out. |
| `Notes` | Nothing | Left empty. Nothing to add. |
| `MEMO kind` (added by MEMO) | Worked out | The MEMO kind of the element, so that a file read back becomes the same kind. |

### Assemblies

An import makes each row a `TrustBoundary`, unless the row says something more exact.

| Column | Stated in MEMO by | How it is filled |
| --- | --- | --- |
| `Name` | `TrustBoundary` | A trust boundary that encloses an exported unit. |
| `Purpose` | `MemoIdentity.shortDescription` | The element's documentation, else its short description. |
| `Category` | `TrustBoundary` | The word for the element's kind. |
| `isInternal` | Worked out | Yes when every enclosed unit is inside the assessed system. |
| `Domain` | Nothing | Left empty. MEMO states a domain for information, not for this. |
| `Characteristics` | Nothing | Left empty. MEMO has no element that states physical characteristics in these words. |
| `Nodes unique` | `TrustBoundary.enclosedElement` | The enclosed units that no other boundary encloses. |
| `Nodes shared` | `TrustBoundary.enclosedElement` | The enclosed units that another boundary encloses too. |
| `Notes` | `TrustBoundary.boundaryType` | As stated. |

### Artifacts

| Column | Stated in MEMO by | How it is filled |
| --- | --- | --- |
| `Name` | `MemoPart`, `DependsOnSOUP` | A part of a unit inside the system, or software from others that the unit depends on, whose kind has a word in this format. |
| `Purpose` | `MemoIdentity.shortDescription` | The element's documentation, else its short description. |
| `Category` | `MemoPart` | The word for the element's kind. |
| `Unit` | Worked out | The unit the element is in. |
| `Supplier` | `SBOMEntry.supplier` | From the bill of materials entry that names the element. |
| `CPE` | `SBOMEntry.cpe` | From the bill of materials entry that names the element. |
| `isVirtualized` | Nothing | Left empty. MEMO does not state it. |
| `Host` | Nothing | Left empty. Not read yet. MEMO states it with its deployment relations. |
| `MEMO kind` (added by MEMO) | Worked out | The MEMO kind of the element, so that a file read back becomes the same kind. |

### Datatypes

An import makes each row a `LogicalExchangeItem`, unless the row says something more exact.

| Column | Stated in MEMO by | How it is filled |
| --- | --- | --- |
| `Name` | `MemoItem`, `CybersecurityAsset.protectedItem` | An item that a link carries, a part stores or an asset stands for. |
| `Purpose` | `MemoIdentity.shortDescription` | The element's documentation, else its short description. |
| `Category` | `MemoItem` | The word for the item's kind. |
| `Domain` | `CybersecurityAsset.informationDomain` | The word for the domain of the asset that stands for the item. Empty when two assets differ. |
| `Characteristics` | Nothing | Left empty. MEMO has no element that states physical characteristics in these words. |
| `Traits` | `MemoItem`, `CybersecurityAsset.assetKind` | The words for what the item carries, and for the kind of asset it is. |
| `Inverse` | Nothing | Left empty. MEMO does not pair a request with its response. |
| `Datatypes` | Nothing | Left empty. The parts of an item are not read yet. |
| `Classification` | Nothing | Left empty. The format lists the classes of a government. MEMO's own data classification is on the exchange, in the last column of Exchanges. |
| `Confidentiality` | `CybersecurityAsset.confidentialityNeed`, `SecurityProperty.impactLevel` | The highest need that an asset about the item states. |
| `Integrity` | `CybersecurityAsset.integrityNeed`, `SecurityProperty.impactLevel` | The highest need that an asset about the item states. |
| `Availability` | `CybersecurityAsset.availabilityNeed`, `SecurityProperty.impactLevel` | The highest need that an asset about the item states. |
| `Privacy` | `SecurityProperty.impactLevel` | From a security property of the asset with the privacy objective. |
| `Safety` | `SecurityProperty.impactLevel` | From a security property of the asset with the safety objective. |
| `isInput` | Worked out | Yes when an exchange brings it into the system. |
| `isOutput` | Worked out | Yes when an exchange takes it out of the system. |
| `isProcessed` | Nothing | Left empty. The export does not work out which unit processes an item. |
| `isStored` | Worked out | Yes when a unit stores it. |
| `Notes` | Worked out | Says which value of the row the model does not state. |
| `MEMO kind` (added by MEMO) | Worked out | The MEMO kind of the element, so that a file read back becomes the same kind. |

### Datastores

An import makes each row a `StoredInformation`, unless the row says something more exact.

| Column | Stated in MEMO by | How it is filled |
| --- | --- | --- |
| `Name` | `StoredInformation` | One row for each item in each unit that keeps it. |
| `Purpose` | `MemoIdentity.shortDescription` | The element's documentation, else its short description. |
| `Unit` | `StoredInformation.storedIn` | The unit the place is in. |
| `Datatype` | `StoredInformation.storedItem` | As stated. |
| `isInternal` | Worked out | Yes when the unit is inside the assessed system. |
| `isEncrypted` | `StoredInformation.encryptedAtRest` | As stated. |
| `Notes` | Worked out | Says which value of the row the model does not state. |

### Channels

An import makes each row a `Interface`, unless the row says something more exact.

| Column | Stated in MEMO by | How it is filled |
| --- | --- | --- |
| `Name` | `Interface`, `LogicalExchange`, `NetworkMedium` | An interface or connection between two units, a flow that nothing else joins, or a network and the units on it. |
| `Purpose` | `MemoIdentity.shortDescription` | The element's documentation, else its short description. |
| `Category` | `NetworkMedium` | The word for a network. Every other channel is a link. |
| `Domain` | Nothing | Left empty. MEMO states a domain for information, not for this. |
| `Characteristics` | Nothing | Left empty. MEMO has no element that states physical characteristics in these words. |
| `isBoundary` | Worked out | Yes when it joins a unit inside the system to one outside it. |
| `isWireless` | `AttackSurface.wireless`, `WirelessPort` | What the attack surface that names one of its ports says, else yes when a port of the link is a wireless port. |
| `Units` | Worked out | The units the link or network joins. |
| `Transport` | Nothing | Left empty. MEMO states one protocol for a link, not one for each layer. It is in the Protocol column. |
| `Network` | Nothing | Left empty. MEMO states one protocol for a link, not one for each layer. It is in the Protocol column. |
| `Network Interface` | Nothing | Left empty. MEMO states one protocol for a link, not one for each layer. It is in the Protocol column. |
| `Notes` | Worked out | Says which value of the row the model does not state. |
| `Protocol` (added by MEMO) | `Interface.protocol` | As stated. |

### Exchanges

An import makes each row a `LogicalTransfer`, unless the row says something more exact.

| Column | Stated in MEMO by | How it is filled |
| --- | --- | --- |
| `From` | Worked out | The unit whose port sends the item, or that the flow starts from. |
| `To` | Worked out | The unit that receives it. |
| `Datatype` | `MemoItem` | The item of the flow. Where no flow is drawn, the topic or payload of the port. |
| `Channel` | `Interface`, `LogicalExchange` | The link the flow runs over. |
| `Purpose` | Nothing | Left empty. The documentation of a flow is not read yet. |
| `Domain` | Nothing | Left empty. MEMO states a domain for information, not for this. |
| `Characteristics` | Nothing | Left empty. MEMO has no element that states physical characteristics in these words. |
| `isInternal` | Worked out | Yes when both units are inside the system. |
| `isBoundary` | Worked out | Yes when one unit is inside the system and the other is not. |
| `isInput` | Worked out | Yes when it enters the system. |
| `isEncrypted` | `SpectraFlowAssertion.encryptedInTransit`, `AttackSurface.encrypted` | What the flow states, else its link, else the attack surface that names one of its ports. |
| `Notes` | Worked out | Says which value of the row the model does not state. |
| `isAuthenticated` (added by MEMO) | `SpectraFlowAssertion.authenticated` | What the flow states, else its link. |
| `Data classification` (added by MEMO) | `SpectraFlowAssertion.dataClassification` | What the flow states, else its link. |
| `Flow` (added by MEMO) | `LogicalTransfer` | The name of the flow, where one is drawn. |

### Capabilities

An import makes each row a `OperationalCapability`, unless the row says something more exact.

| Column | Stated in MEMO by | How it is filled |
| --- | --- | --- |
| `Name` | `OperationalCapability` | A capability inside the assessed system. |
| `Purpose` | `MemoIdentity.shortDescription` | The element's documentation, else its short description. |
| `Parent` | Nothing | Left empty. The links of a capability are not read yet. |
| `DependsOn` | Nothing | Left empty. The links of a capability are not read yet. |
| `Functions` | Nothing | Left empty. The links of a capability are not read yet. |
| `Confidentiality` | Nothing | Left empty. MEMO states a protection need for an asset, not for a capability. |
| `Integrity` | Nothing | Left empty. MEMO states a protection need for an asset, not for a capability. |
| `Availability` | Nothing | Left empty. MEMO states a protection need for an asset, not for a capability. |
| `Privacy` | Nothing | Left empty. MEMO states a protection need for an asset, not for a capability. |
| `Safety` | Nothing | Left empty. MEMO states a protection need for an asset, not for a capability. |
| `Notes` | Nothing | Left empty. Nothing to add. |

### Threads

MEMO does not export this table. Not exported yet. MEMO states it with a functional flow or an end to end flow.

### Flows

MEMO does not export this table. Not exported yet. It holds the steps of a thread, and threads are not exported.

### Functions

An import makes each row a `SystemFunction`, unless the row says something more exact.

| Column | Stated in MEMO by | How it is filled |
| --- | --- | --- |
| `Name` | `MemoFunction`, `AllocatedTo` | A function that the system or one of its parts performs, or that is allocated to it. |
| `Purpose` | `MemoIdentity.shortDescription` | The element's documentation, else its short description. |
| `Domain` | Nothing | Left empty. MEMO states a domain for information, not for this. |
| `Characteristics` | Nothing | Left empty. MEMO has no element that states physical characteristics in these words. |
| `Parent` | Worked out | The function it is written inside. |
| `isSystem` | `SystemFunction` | Yes for a system function. |
| `isCollaborative` | Nothing | Left empty. MEMO does not state it. |
| `Notes` | Nothing | Left empty. Nothing to add. |
| `MEMO kind` (added by MEMO) | Worked out | The MEMO kind of the element, so that a file read back becomes the same kind. |

### Missions

MEMO does not export this table. Not exported yet. The mission part of the format is optional, and MEMO states it with workflows, scenarios and steps.

### Mission phases

MEMO does not export this table. Not exported yet. The mission part of the format is optional, and MEMO states it with workflows, scenarios and steps.

### Tasks

MEMO does not export this table. Not exported yet. The mission part of the format is optional, and MEMO states it with workflows, scenarios and steps.

### Agents

An import makes each row a `User`, unless the row says something more exact.

| Column | Stated in MEMO by | How it is filled |
| --- | --- | --- |
| `Name` | `User`, `InteractsInContext`, `SBOMEntry.supplier` | A person who interacts with the system, or the supplier of an artifact. |
| `Purpose` | `MemoIdentity.shortDescription` | The element's documentation, else its short description. |
| `Category` | `User` | The word for the element's kind. A supplier is a supplier. |
| `Domain` | Nothing | Left empty. MEMO states a domain for information, not for this. |
| `Notes` | Nothing | Left empty. Nothing to add. |

### Attackers

An import makes each row a `ThreatActor`, unless the row says something more exact.

| Column | Stated in MEMO by | How it is filled |
| --- | --- | --- |
| `Name` | `ThreatActor` | As stated. |
| `Purpose` | `MemoIdentity.shortDescription` | The element's documentation, else its short description. |
| `Category` | `ThreatActor` | The word for the element's kind. |
| `Accesses` | `AttackSurface.reachableBy`, `AttackSurface.exposedElement` | The units with an entry point that the actor can reach. |
| `Performs` | Nothing | Left empty. Not read yet. MEMO states it with attack techniques. |
| `Impersonates` | Nothing | Left empty. MEMO does not state it. |
| `MitigatedBy` | `AttributedToThreatActor`, `Mitigates` | The mitigations of the actor's threats. |
| `Notes` | Nothing | Left empty. Nothing to add. |

### Mitigations

An import makes each row a `CyberMitigation`, unless the row says something more exact.

| Column | Stated in MEMO by | How it is filled |
| --- | --- | --- |
| `MitigationOption` | `CyberMitigation` | As stated. |
| `Control Name` | `CyberMitigation.controlReference` | One row for each control of the catalog, else the name of the mitigation. |
| `Kind` | Worked out | Always a unit: MEMO names the parts a mitigation protects. |
| `Mitigated Element` | `CyberMitigation.protectedElement` | The unit the protected part is in. |
| `Notes` | `CyberMitigation.controlCatalog` | Says which value of the row the model does not state. |

### Assets

This table is MEMO's own. It is in the JSON file only.

An import makes each row a `CybersecurityAsset`, unless the row says something more exact.

| Column | Stated in MEMO by | How it is filled |
| --- | --- | --- |
| `Name` | `CybersecurityAsset` | As stated. |
| `Purpose` | `MemoIdentity.shortDescription` | The element's documentation, else its short description. |
| `Asset kind` | `CybersecurityAsset.assetKind` | As stated. |
| `Information` | `CybersecurityAsset.protectedItem` | As stated. |
| `Held by` | `CybersecurityAsset.holder` | As stated. |
| `Component kind` | `CybersecurityAsset.holder`, `CybersecurityAsset.protectedItem` | The kinds of the elements that hold the asset and of the information it is. |
| `Trust zone` | `TrustBoundary.enclosedElement` | The trust boundaries that enclose what holds the asset. |
| `Domain` | `CybersecurityAsset.informationDomain` | As stated. |
| `Confidentiality` | `CybersecurityAsset.confidentialityNeed` | As stated. |
| `Integrity` | `CybersecurityAsset.integrityNeed` | As stated. |
| `Availability` | `CybersecurityAsset.availabilityNeed` | As stated. |

### Entry points

This table is MEMO's own. It is in the JSON file only.

An import makes each row a `AttackSurface`, unless the row says something more exact.

| Column | Stated in MEMO by | How it is filled |
| --- | --- | --- |
| `Name` | `AttackSurface` | As stated. |
| `Purpose` | `MemoIdentity.shortDescription` | The element's documentation, else its short description. |
| `Units` | `AttackSurface.exposedElement` | The units it is on. |
| `Channels` | `AttackSurface.exposedElement` | The links that run over a port it names. |
| `Exposure` | `AttackSurface.exposureLevel` | As stated. |
| `Reached by` | `AttackSurface.reachableBy` | As stated. |
| `Wireless` | `AttackSurface.wireless` | As stated. |
| `Encrypted` | `AttackSurface.encrypted` | As stated. |

### Threats

This table is MEMO's own. It is in the JSON file only.

An import makes each row a `Threat`, unless the row says something more exact.

| Column | Stated in MEMO by | How it is filled |
| --- | --- | --- |
| `Name` | `Threat` | As stated. |
| `Purpose` | `MemoIdentity.shortDescription` | The element's documentation, else its short description. |
| `Categories` | `Threat.threatCategory` | As stated. |
| `Threatens` | `ThreatenedBy` | As stated. |
| `Attacker` | `AttributedToThreatActor` | As stated. |
| `Mitigated by` | `Mitigates` | As stated. |

### Vulnerabilities

This table is MEMO's own. It is in the JSON file only.

An import makes each row a `Vulnerability`, unless the row says something more exact.

| Column | Stated in MEMO by | How it is filled |
| --- | --- | --- |
| `Name` | `Vulnerability` | As stated. |
| `Purpose` | `MemoIdentity.shortDescription` | The element's documentation, else its short description. |
| `CVE` | `Vulnerability.cveReference` | As stated. |
| `CWE` | `Vulnerability.cweReference` | As stated. |
| `CVSS score` | `Vulnerability.cvssBaseScore` | As stated. |
| `CVSS vector` | `Vulnerability.cvssVector` | As stated. |
| `Affects` | `Vulnerability.affectedElement` | As stated. |
| `Decisions` | `VulnerabilityAssessment` | The software and the status of each decision. |

## Words for kinds and values

A word can stand for several MEMO elements. An import then uses the MEMO kind that the row names, or the element marked below. Where neither says it, the import reports the word.

| Column | In MEMO | Word in the file |
| --- | --- | --- |
| `Artifacts.Category` | `HardwareComponent` | Hardware (an import chooses this one) |
| `Artifacts.Category` | `HardwareAssembly` | Hardware |
| `Artifacts.Category` | `FirmwareComponent` | Firmware |
| `Artifacts.Category` | `ProcessingNode` | Hardware |
| `Artifacts.Category` | `MemoryDevice` | StorageMedia |
| `Artifacts.Category` | `NetworkInterface` | NetworkController |
| `Artifacts.Category` | `OperatingSystem` | OperatingSystem |
| `Artifacts.Category` | `Hypervisor` | Hypervisor |
| `Artifacts.Category` | `SoftwareComponent` | Application |
| `Artifacts.Category` | `SoftwareModule` | Library |
| `Artifacts.Category` | `RuntimeEnvironment` | Platform |
| `Artifacts.Category` | `ContainerRuntime` | ContainerManager |
| `Artifacts.Category` | `CloudDataStore` | Database |
| `Artifacts.Category` | `ProcessingNode` with `ProcessingNodeKind::DSP` | DSP |
| `Units.Traits` | `Sensor` | Sensor |
| `Units.Traits` | `Actuator` | Actuator |
| `Units.Traits` | `UserInterface` | UI |
| `Units.Traits` | `ProcessingNode` | ProcessingElement |
| `Units.Traits` | `LogicalComponent` with `ComponentRoleKind::userInterface` | UI (an import chooses this one) |
| `Units.Traits` | `LogicalComponent` with `ComponentRoleKind::controlElement` | Controller |
| `Units.Traits` | `CyberMitigation` with `CyberControlKind::authentication` | IdentificationAuthentication |
| `Units.Traits` | `CyberMitigation` with `CyberControlKind::authorization` | AccessControl |
| `Units.Traits` | `CyberMitigation` with `CyberControlKind::audit` | AuditMechanism |
| `Units.Traits` | `CyberMitigation` with `CyberControlKind::monitoring` | MonitoringMechanism |
| `Units.Traits` | `CyberMitigation` with `CyberControlKind::encryption` | Crypto |
| `Datatypes.Category` | `MemoItem` | Information |
| `Datatypes.Category` | `LogicalExchangeItem` with `FlowContentKind::energy` | Resource |
| `Datatypes.Category` | `InterfaceItem` with `InterfaceItemKind::energy` | Resource |
| `Datatypes.Category` | `LogicalExchangeItem` with `FlowContentKind::material` | Resource |
| `Datatypes.Category` | `InterfaceItem` with `InterfaceItemKind::material` | Resource |
| `Datatypes.Category` | `LogicalExchangeItem` with `FlowContentKind::fluid` | Resource |
| `Datatypes.Category` | `InterfaceItem` with `InterfaceItemKind::fluid` | Resource |
| `Datatypes.Category` | `LogicalExchangeItem` with `FlowContentKind::mechanicalForce` | Resource |
| `Datatypes.Category` | `InterfaceItem` with `InterfaceItemKind::mechanicalForce` | Resource |
| `Datatypes.Category` | `InterfaceItem` with `InterfaceItemKind::signal` | Signal |
| `Datatypes.Traits` | `LogicalExchangeItem` with `FlowContentKind::command` | Command (an import chooses this one) |
| `Datatypes.Traits` | `LogicalExchangeItem` with `FlowContentKind::status` | Status |
| `Datatypes.Traits` | `LogicalExchangeItem` with `FlowContentKind::measurement` | SensorData |
| `Datatypes.Traits` | `LogicalExchangeItem` with `FlowContentKind::alarm` | Alert |
| `Datatypes.Traits` | `LogicalExchangeItem` with `FlowContentKind::configuration` | Configuration (an import chooses this one) |
| `Datatypes.Traits` | `InterfaceItem` with `InterfaceItemKind::command` | Command |
| `Datatypes.Traits` | `CybersecurityAsset` with `AssetKind::credential` | Credential |
| `Datatypes.Traits` | `CybersecurityAsset` with `AssetKind::configuration` | Configuration |
| `Datatypes.Traits` | `CybersecurityAsset` with `AssetKind::auditRecord` | AuditRecord |
| `Datatypes.Traits` | `CybersecurityAsset` with `AssetKind::software` | ArtifactImage |
| `Datatypes.Domain` | `CybersecurityAsset` with `InformationDomainKind::application` | Application |
| `Datatypes.Domain` | `CybersecurityAsset` with `InformationDomainKind::security` | Security |
| `Datatypes.Domain` | `CybersecurityAsset` with `InformationDomainKind::maintenance` | Maintenance |
| `Datatypes.Domain` | `CybersecurityAsset` with `InformationDomainKind::carrier` | Carrier |
| `Datatypes.ImpactLevel` | `CybersecurityAsset` with `SecurityNeedKind::low` | Low |
| `Datatypes.ImpactLevel` | `CybersecurityAsset` with `SecurityNeedKind::medium` | Moderate |
| `Datatypes.ImpactLevel` | `CybersecurityAsset` with `SecurityNeedKind::high` | High |
| `Datatypes.ImpactLevel` | `CybersecurityAsset` with `SecurityNeedKind::veryHigh` | VeryHigh |
| `Datatypes.ImpactLevel` | `SecurityProperty` with `CriticalityKind::low` | Low |
| `Datatypes.ImpactLevel` | `SecurityProperty` with `CriticalityKind::medium` | Moderate |
| `Datatypes.ImpactLevel` | `SecurityProperty` with `CriticalityKind::high` | High |
| `Datatypes.ImpactLevel` | `SecurityProperty` with `CriticalityKind::catastrophic` | VeryHigh |
| `Channels.Category` | `NetworkMedium` | Network |
| `Assemblies.Category` | `TrustBoundary` | Group |
| `Agents.Category` | `User` | Operator |
| `Attackers.Category` | `ThreatActor` | Attacker |
<!-- exchange-mapping:end -->
