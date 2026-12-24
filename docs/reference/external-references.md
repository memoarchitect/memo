# External references

MEMO builds on published languages, methods, standards and open-source projects. This page lists the main ones with a public link and states what MEMO takes from each.

A listing here is an acknowledgement. It does not mean that the publisher endorses MEMO, or that MEMO or a model made with it conforms to the source. The descriptions are MEMO's own. All names and trademarks belong to their owners.

## Modeling language

| Reference | What MEMO takes from it |
| --- | --- |
| [OMG SysML v2](https://www.omg.org/spec/SysML/2.0/) | The language of every MEMO definition and model. The specification is the authority on what is valid. |
| [OMG KerML](https://www.omg.org/spec/KerML/1.0/) | The kernel language beneath SysML v2, and the project archive format used for `.kpar` files. |
| [SysML v2 Release](https://github.com/Systems-Modeling/SysML-v2-Release) | The published grammar, standard libraries and examples that MEMO Tools is tested against. |
| [SysML v2 Library for AADL](https://github.com/Systems-Modeling/SysML-v2-AADL-Release) | The library whose types MEMO's software, hardware and deployment definitions specialize. |
| [SysML domain libraries](https://github.com/elan8/sysml-domain-libraries) | A comparison for domain vocabulary written as SysML v2 libraries. MEMO does not depend on it. |

## Compilers and packaging

MEMO Tools and MEMO Architect compile a model with one of three compilers. [Choose a compiler](../how-to/install/compilers.md) explains how to install and select each one.

| Reference | How MEMO uses it |
| --- | --- |
| [SysIDE Pro](https://sensmetry.com/syside/) | Supported compiler, `syside`. It is commercial and is installed separately. |
| [OpenSysML](https://github.com/Open-MBEE/OpenSysML) | Supported compiler, `opensysml`. It is open source and is installed with MEMO Tools. |
| [SysML Toolkit](https://github.com/Open-MBEE/sysml-toolkit) | Supported compiler, `sysml-toolkit`. It is open source and is installed separately. MEMO's continuous integration uses it. |
| [Sysand](https://docs.sysand.org/) | Builds the `.kpar` archives and exchanges model packages. |

## Architecture methods

| Reference | What MEMO takes from it |
| --- | --- |
| [Arcadia](https://mbse-capella.org/arcadia.html) | The progression from operational analysis through functional and logical architecture, and functional chains that cross the system boundary. |
| [Arcadia library for SysML v2](https://github.com/eclipse-capella/arcadia-sysmlv2-lib) | A comparison for expressing Arcadia concepts with native SysML v2 constructs. |
| [SYSMOD](https://mbse4u.com/sysmod/) | Allocation from the logical to the product architecture, and the pattern for preconditions and postconditions. |
| [AADL, SAE AS5506](https://www.sae.org/standards/as5506d-architecture-analysis-design-language-aadl/) | Processes, threads, ports, timing properties, and the binding of software to processors and memory. |
| [Views and Beyond](https://www.sei.cmu.edu/library/documenting-software-architectures-views-and-beyond-second-edition/) | The separation of module, component-and-connector and layered views of software. |
| [ISO/IEC/IEEE 42010](https://standards.ieee.org/ieee/42010/6846/) | Stakeholders, concerns, viewpoints, views and correspondences. |

## Behavior and middleware

| Reference | What MEMO takes from it |
| --- | --- |
| [BehaviorTree.CPP](https://www.behaviortree.dev/) | The node families of a behavior tree. |
| [ROS 2](https://docs.ros.org/) | Nodes, topics, services, actions and quality-of-service settings in the [ROS 2 package](../ontology/middleware/ros.md). |

## Safety, software and usability

These standards are sold by their publishers. Each link opens the public catalog page.

| Reference | What MEMO takes from it |
| --- | --- |
| [ISO 14971](https://www.iso.org/standard/72704.html) | The path from hazard to harm, risk evaluation and risk control. |
| [ISO 13485](https://www.iso.org/standard/59752.html) | Quality management records for design and development. |
| [IEC 62304](https://webstore.iec.ch/en/publication/6792) | Software items and units, safety classes, and software of unknown provenance. |
| [IEC 62366-1](https://webstore.iec.ch/en/publication/21863) | Use specification, use errors and usability evaluation. |
| [IEC 60601-1](https://webstore.iec.ch/en/publication/67497) | Essential performance and basic safety of electrical equipment. |
| [IEC 60812](https://webstore.iec.ch/en/publication/26359) | Failure modes and effects analysis. |
| [IEC 61025](https://webstore.iec.ch/en/publication/4311) | Fault tree analysis. |
| [FDA Quality Management System Regulation](https://www.fda.gov/medical-devices/postmarket-requirements-devices/quality-management-system-regulation-qmsr) | Design control records for 21 CFR Part 820. This source is free to read. |
| [21 CFR Part 801](https://www.ecfr.gov/current/title-21/chapter-I/subchapter-H/part-801) | FDA device labeling. This source is free to read. |
| [Regulation (EU) 2017/745](https://eur-lex.europa.eu/eli/reg/2017/745/oj) | The EU MDR. This source is free to read. |

## Cybersecurity

| Reference | What MEMO takes from it |
| --- | --- |
| [OMG SPECTRA](https://www.omg.org/spec/SPECTRA/) | The [Cybersecurity layer](../ontology/cybersecurity.md#how-this-layer-relates-to-spectra) is based on its ideas about what a system description must state before an assessment. |
| [IEC 81001-5-1](https://webstore.iec.ch/en/publication/63293) | Security activities in the health software life cycle. The link opens the catalog page. |
| [FDA cybersecurity guidance](https://www.fda.gov/regulatory-information/search-fda-guidance-documents/cybersecurity-medical-devices-quality-management-system-considerations-and-content-premarket) | The cybersecurity records expected in a premarket submission. |
| [STRIDE](https://learn.microsoft.com/en-us/azure/security/develop/threat-modeling-tool-threats) | Six of the threat categories. |
| [MITRE ATT&CK](https://attack.mitre.org/), [EMB3D](https://emb3d.mitre.org/) and [CAPEC](https://capec.mitre.org/) | Catalogs that an attack technique can cite. |
| [CWE](https://cwe.mitre.org/) and [CVE](https://www.cve.org/) | Published identifiers for a kind of weakness and for a known vulnerability. |
| [CVSS](https://www.first.org/cvss/) | The severity score and vector recorded for a vulnerability. |
| [OpenVEX](https://github.com/openvex/spec) | The statuses and justifications of a vulnerability assessment, and the VEX document that Architect exports. |
| [CycloneDX](https://cyclonedx.org/) and [SPDX](https://spdx.dev/) | Formats that a software bill of materials can use. |

## Clinical and device sources

| Reference | What MEMO takes from it |
| --- | --- |
| [Foundational Model of Anatomy](https://github.com/uw-sig/FMA) | The source of the [Anatomy extension](../ontology/extensions/anatomy.md#understand-the-anatomy-vocabulary), used under CC BY 4.0. |
| [GPCA pump requirements](https://crisys.cs.umn.edu/gpca.shtml) | Source material for the [GPCA case study](../case-studies/gpca/index.md). |
| [Open PCA Pump](https://openpcapump.santoslab.org/) | Source material for the same case study. |

## Modeling and documentation tools

These projects influenced the design of MEMO Architect.

| Reference | What MEMO takes from it |
| --- | --- |
| [Capella](https://mbse-capella.org/) | Modeling guided by the architecture layers. |
| [EventCatalog](https://www.eventcatalog.dev/) | A browsable architecture catalog, and the organization of the application into features. |
| [LikeC4](https://likec4.dev/) | Architecture diagrams that open at a simple level and show more detail on request. |
