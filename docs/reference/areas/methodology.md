# Methodology

**Source:** `src/methodology/`  
**Namespace:** `memo::methodology`

[Source layout](../index.md#source-layout)

A methodology specifies the library scope and rule policies used by a project. The package declaring a `MethodologyDefinition` selects ontology packages through public imports. A project's `ModelMethodBinding` references that methodology. The selected definitions remain the same library types; the methodology determines which packages and policies are included for this project.

For example, a project may need operational, functional and safety-risk definitions before it has deployment information. Its methodology can select that scope and later be extended when deployment becomes part of the model. This selection must reflect the review being performed; excluding a package does not establish that the corresponding engineering work is unnecessary.

Rule policies record permitted tailoring, including the affected rule, disposition and rationale. A `QualityGate` records a workflow stage and pass criteria. Declaring either record does not demonstrate that a review has occurred or that its criteria have been met.

![Methodology: every element definition it declares, by subfolder.](../../assets/ontology/area-methodology.svg){ .memo-presentation-graphic }

## Namespace structure

```text
methodology/
├── core/
├── archetypes/
├── profiles/
├── patterns/
├── viewpoints/
├── rules/
├── workflow/
└── gates/
```

## Elements

| Namespace | Element families | Purpose |
| --- | --- | --- |
| `core` | `MethodologyLibrary`, `MethodologyDefinition`, `ResolvedMethodology`, `ModelMethodBinding`, `DhfDocumentBinding` | Define and resolve a model's method |
| `archetypes` | `Archetype` definitions | Describe reusable project shapes |
| `profiles` | named methodology profiles | Select predefined ontology scope |
| `patterns` | `ModelingPattern` | Describe repeatable modeling expectations |
| `viewpoints` | methodology viewpoint selection | Select views by scope or lifecycle stage |
| `rules` | `ElementUsageRule`, `RelationUsageRule` | State permitted and required vocabulary use |
| `workflow` | `MethodologyWorkflowStep` | Define ordered methodology work |
| `gates` | `QualityGate` | Define review boundaries and required checks |

## Relationships

Methodology uses references and scope bindings rather than creating a separate
set of domain relationships. A methodology selects ordinary SysML packages by
publicly importing them in the package that declares it, including optional
extension packages outside `src/`.

## Enumerations

Methodology uses shared values for workflow stage, rule strength, lifecycle
scope, included layers, and artifact requirements.

## Extensions

An extension is an ordinary SysML package outside `src/`, with one facade
package that publicly imports the rest of it. A project or a methodology brings
it in by publicly importing that facade.

| Location | Purpose |
| --- | --- |
| `extensions/template/` | Extension package skeleton (source under `model/`) |
| `extensions/clinical/` | Clinical-procedure vocabulary |
| `extensions/aadl/` | AADL (SAE AS5506) correspondence profile and runtime families |
| `extensions/cloud/` | Networked services and managed data stores |
| `extensions/container/` | OCI container images and runtimes |
| `extensions/messaging/` | Message items, directional ports, topic interfaces, brokers, and delivery semantics |
| `extensions/ros/` | ROS 2 nodes, messages, topic/service/action interfaces, QoS, and containerized deployment |

The rules an extension follows — relations specialize base relations, and every
definition carries the extension's prefix — are in `extensions/README.md`.

## SysML source

[Browse the generated methodology API](../../sysml-api/index.md#methodology).
