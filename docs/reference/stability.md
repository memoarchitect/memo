# What stays the same in 2.x

From version 1.0, MEMO follows [semantic versioning](https://semver.org/). A model that works with 2.0 works with every later 2.x release. A change that breaks a model needs version 3.0.

The packages of MEMO share the first number of their version, and the other two count for each package on its own. Use packages with the same first number together, and pin exact versions in a project under design control. [Versions and releases](versions.md) lists the versions that were tested together.

## Coming from 1.x

Version 2.0 divides the ontology into [packages](../architecture/packages.md) and moves the fields of single disciplines out of the operational layer. `memo migrate-packages` makes the changes a model needs, and names the ones you have to make yourself. If a model needs it, `memo validate` says so.

## What the promise covers

| Part | What does not change in 2.x |
| --- | --- |
| Ontology | The names of definitions, attributes, relationship ends, enumeration values and packages, and their meaning. The type of an attribute does not change, and an optional attribute does not become required |
| Clause library | The names of the standards and clauses |
| Rules | The id of a rule and what it checks |
| Document templates | The id of a template |
| Command line | The names of the commands and options of `memo` and `memo-architect` |
| Code | The names that `@memoarchitect/tools` and `@memoarchitect/architect/plugin` export |
| Project files | A project that opens in 2.0 opens in later 2.x releases |

## What can change in a 2.x release

- New definitions, optional attributes, enumeration values, clauses, templates and commands.
- New rules, at the severity of a warning or lower. A new rule can report something in a model that had no findings. A project can tailor it.
- A rule can be corrected when it reports something that is not a fault, or misses a fault that it says it checks. The release notes name each one.
- The text of rules, labels, descriptions and document templates.
- The pages of MEMO Architect, and how diagrams are drawn.
- The generated short ids of elements that state no id of their own. State `providedId` on an element that other records refer to.
- The supported versions of the SysML compilers.

A name that will be removed in 3.0 is first marked as deprecated in a 2.x release, with its replacement.

## What is still a draft

These parts are in 2.0 so that you can use them, but they are not covered by the promise. A 2.x release can change them, and its release notes say how to update a model.

| Part | Why |
| --- | --- |
| SPECTRA: `SpectraFlowAssertion`, `SpectraDataClassificationKind`, `ExchangeTerm`, `ExchangeField`, and the export and import in MEMO Architect | They follow SPECTRA 1.0 beta 1. OMG can change the format before the final version |
| Behavior trees: `BehaviorTree` and its nodes | New in 1.0 |
| `ControlledArtifact`, `DocumentDefinition` and `DhfDocumentBinding` | They overlap. One way to record a document will replace them |
| The `memo-query` block in documents and dashboards, and the `memo.dhf.yaml` file | A standard query language and one way to choose documents will replace them |

## Standards and regulations

The clause library records which edition of a standard or regulation it describes. When a new edition is published, a 2.x release can add its clauses. It does not remove the clauses that a model already refers to.

MEMO helps a team to organize its records. Using it does not make a product or a process compliant.
