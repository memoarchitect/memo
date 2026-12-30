# The packages of MEMO

`@memoarchitect/ontology` declares nothing itself. It brings in 18 packages, and `import memo::*` makes all of them available. Most projects need no more than that. A model made with MEMO 1.2 works as it is.

Each layer and each discipline is a package of its own. You can install one alone, and extend one without the others.

```mermaid
flowchart BT
  basics["Basic elements<br/>core · diagrams · documents · standards"]
  operational --> basics
  functional --> operational
  logical --> functional
  implementation --> logical
  realization --> implementation
  architecture["architecture<br/>spans the layers"] --> realization
  disciplines["Disciplines<br/>requirements · risk · cybersecurity · human-factors · verification"] --> basics
  disciplines -.->|the layers they analyze| implementation
  assurance["assurance<br/>spans the disciplines"] --> disciplines
  assurance --> architecture
  clinical["clinical"] --> operational
  clinical --> anatomybase["anatomy-base"] --> basics
```

An arrow goes from a package to the one it builds on.

| Package | Kind | Contains | Builds on |
| --- | --- | --- | --- |
| [`core`](https://github.com/memoarchitect/memo/tree/main/packages/core) | Basic elements | Identity, relationships, consistency rules, terms, units and quantities | Nothing |
| [`diagrams`](https://github.com/memoarchitect/memo/tree/main/packages/diagrams) | Basic elements | Diagram types: viewpoints, view definitions, layout and matrices | `core` |
| [`documents`](https://github.com/memoarchitect/memo/tree/main/packages/documents) | Basic elements | Controlled artifacts, document sections and tracing to the clauses of a standard | `core` |
| [`standards`](https://github.com/memoarchitect/memo/tree/main/packages/standards) | Basic elements | The standards and their clauses | `documents` |
| [`operational`](https://github.com/memoarchitect/memo/tree/main/packages/operational) | Layer | Use contexts, users, use cases, workflows, scenarios and steps | `diagrams`, `documents`, `standards` |
| [`functional`](https://github.com/memoarchitect/memo/tree/main/packages/functional) | Layer | Functions, functional flows, scenarios and exchanges | `operational` |
| [`logical`](https://github.com/memoarchitect/memo/tree/main/packages/logical) | Layer | Systems, components, interfaces, states and behavior trees | `functional` |
| [`implementation`](https://github.com/memoarchitect/memo/tree/main/packages/implementation) | Layer | Software, SOUP, hardware and user interface | `logical` |
| [`realization`](https://github.com/memoarchitect/memo/tree/main/packages/realization) | Layer | Deployment, physical parts and middleware | `implementation` |
| [`architecture`](https://github.com/memoarchitect/memo/tree/main/packages/architecture) | Spans the layers | Design decisions and variants | `realization` |
| [`requirements`](https://github.com/memoarchitect/memo/tree/main/packages/requirements) | Discipline | Needs, requirements and what they are derived from | `operational` |
| [`risk`](https://github.com/memoarchitect/memo/tree/main/packages/risk) | Discipline | Hazards, harms, risk controls, FMEA, essential performance and post-market surveillance | `diagrams`, `documents`, `standards` |
| [`cybersecurity`](https://github.com/memoarchitect/memo/tree/main/packages/cybersecurity) | Discipline | Assets, threats, attack paths, controls and vulnerabilities | `implementation`, `requirements`, `risk`, `verification` |
| [`human-factors`](https://github.com/memoarchitect/memo/tree/main/packages/human-factors) | Discipline | Critical tasks, use errors and hazard-related use scenarios | `operational` |
| [`verification`](https://github.com/memoarchitect/memo/tree/main/packages/verification) | Discipline | Test workflows, cases, evidence and coverage | `functional`, `requirements` |
| [`assurance`](https://github.com/memoarchitect/memo/tree/main/packages/assurance) | Spans the disciplines | Traceability rules, change control, releases of regulated devices and clinical evaluation | `architecture`, `cybersecurity`, `human-factors` |
| [`extension-clinical`](https://github.com/memoarchitect/memo/tree/main/packages/extension-clinical) | Domain | Clinical procedures, indications and instruments | `extension-anatomy-base`, `operational` |
| [`extension-anatomy-base`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-base) | Domain | `AnatomyEntity`, the root of all anatomy | `core` |

On npm each name starts with `@memoarchitect/`, and on Sysand with `memoarchitect/memo-`.

## The rules between packages

- **A layer builds on the layer before it.** The functional layer uses the operational one, and never the other way round.
- **A layer never uses a discipline.** A discipline can name an element of a layer. A critical task is in human factors, and the step it is a kind of is in the operational layer.
- **The basic elements know no layer.** `documents` and `diagrams` say what a document section or a diagram type is. Each layer and discipline brings its own document templates, viewpoints and diagram types.
- **`architecture` spans the layers, and `assurance` spans the disciplines.** What belongs to one layer or one discipline only is in its own package.

MEMO 1.x keeps a few names where they were before the packages were divided, so that no model has to change. [What is deprecated](../reference/stability.md#what-is-deprecated) lists them, and where they go in 2.0.

**Every definition is in one package only.** If two packages declared the same type, a model that uses both would have two different types with one name. A package that needs a type from another one builds on that package, and `memo::*` makes all of them available together.

The [SysML v2 Library for AADL](https://github.com/Systems-Modeling/SysML-v2-AADL-Release) is in `implementation`, unmodified, because software processes, threads and ports build on it. The `realization` package uses it from there, for processors, memory and the binding of software to them. The logical layer does not know it.

CI compiles each package with only the packages it builds on. A package that uses one it does not list fails there.

## What stays outside

| Package | Why |
| --- | --- |
| The [anatomy packages](../ontology/extensions/anatomy.md) | They hold more than 100,000 structures. Add the body systems your model uses |
| `methodology-default` | A project chooses its methodology |
| `extension-risk-analysis` | Deprecated. Its content is in `risk` |
| `tools` | It is a program, not a model |

## Use one package alone

Install the package and import what you use. Its README names the first import:

```bash
npm install @memoarchitect/risk
```

```sysml
private import memo_assurance_safety_risk::*;
```

To add your own types, specialize one of the package's types in a package of your own. See [Create an extension](../ontology/extensions/authoring.md).

## Names that several packages share

Some groups have a part in several packages. The value lists are one: `memo_core_enumerations_risk` has the ones of the risk package. `memo_core_enumerations` brings all parts together and comes with `@memoarchitect/ontology`. A project can import either. A package that builds on part of MEMO imports the part, because the combined name needs the whole ontology.
