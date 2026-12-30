# The packages of MEMO

MEMO is organized as its architecture and assurance V-model. If you know this picture, you know where everything is:

[![The MEMO V-model: five architecture layers from operational to realization, five disciplines that cross them, and the band for assurance and traceability.](../assets/memo-architecture-assurance-v-model.png){ .memo-presentation-graphic }](../assets/memo-architecture-assurance-v-model.png)

Folders, packages, names and menus use the words of the picture, in its order.

| In the picture | Question it answers | Folder in `src/` | Package | Path |
| --- | --- | --- | --- | --- |
| **Architecture layers** | | `architecture/` | [`architecture`](https://github.com/memoarchitect/memo/tree/main/packages/architecture) | `memo::architecture` |
| 1 · Operational | What users need to accomplish | `architecture/operational/` | [`operational`](https://github.com/memoarchitect/memo/tree/main/packages/operational) | `memo::architecture::operational` |
| 2 · Functional | What the system has to accomplish | `architecture/functional/` | [`functional`](https://github.com/memoarchitect/memo/tree/main/packages/functional) | `memo::architecture::functional` |
| 3 · Logical | How the system will work | `architecture/logical/` | [`logical`](https://github.com/memoarchitect/memo/tree/main/packages/logical) | `memo::architecture::logical` |
| 4 · Implementation | How it is built | `architecture/implementation/` | [`implementation`](https://github.com/memoarchitect/memo/tree/main/packages/implementation) | `memo::architecture::implementation` |
| 5 · Realization | How it is assembled and deployed | `architecture/realization/` | [`realization`](https://github.com/memoarchitect/memo/tree/main/packages/realization) | `memo::architecture::realization` |
| **Disciplines** | | `assurance/` | [`assurance`](https://github.com/memoarchitect/memo/tree/main/packages/assurance) | `memo::assurance` |
| Requirements | What it must do, and why | `assurance/requirements/` | [`requirements`](https://github.com/memoarchitect/memo/tree/main/packages/requirements) | `memo::assurance::requirements` |
| Safety / Risk | What can harm someone, and what prevents it | `assurance/risk/` | [`risk`](https://github.com/memoarchitect/memo/tree/main/packages/risk) | `memo::assurance::risk` |
| Cybersecurity | What can be attacked, and what protects it | `assurance/cybersecurity/` | [`cybersecurity`](https://github.com/memoarchitect/memo/tree/main/packages/cybersecurity) | `memo::assurance::cybersecurity` |
| Human Factors | How people can use it safely | `assurance/human_factors/` | [`human-factors`](https://github.com/memoarchitect/memo/tree/main/packages/human-factors) | `memo::assurance::human_factors` |
| Verification & Validation | How it is shown to be right | `assurance/verification/` | [`verification`](https://github.com/memoarchitect/memo/tree/main/packages/verification) | `memo::assurance::verification_validation` |
| **Assurance & Traceability** | How the evidence fits together | `assurance/traceability/` | `assurance` | `memo::assurance` |

Three folders stand beside the V. `foundation/` holds what every layer and discipline uses. `clinical/` holds the procedures the device is used in, above the operational layer. `anatomy/` holds the structures of the body.

## One import

You don't need to know which package a type is in. One import makes all of them available:

```sysml
private import memo::*;
```

It is the file `src/memo.sysml`, published as `@memoarchitect/ontology`. The file declares nothing itself. It brings in the layers, the disciplines, the foundation and the clinical package. Most projects need no more than that, and the rest of this page is for those who install or extend a part.

## What each package builds on

Each layer and each discipline is a package of its own. You can install one alone, and extend one without the others.

```mermaid
flowchart BT
  basics["Foundation<br/>core · diagrams · documents · standards"]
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
| [`core`](https://github.com/memoarchitect/memo/tree/main/packages/core) | Foundation | Identity, elements, relationships, consistency rules, terms, units and quantities | Nothing |
| [`diagrams`](https://github.com/memoarchitect/memo/tree/main/packages/diagrams) | Foundation | Diagram types: viewpoints, view definitions, layout and matrices | `core` |
| [`documents`](https://github.com/memoarchitect/memo/tree/main/packages/documents) | Foundation | Controlled artifacts, document sections and tracing to the clauses of a standard | `core` |
| [`standards`](https://github.com/memoarchitect/memo/tree/main/packages/standards) | Foundation | The standards and their clauses | `documents` |
| [`operational`](https://github.com/memoarchitect/memo/tree/main/packages/operational) | Layer | Use contexts, users, use cases, workflows, scenarios and steps | `diagrams`, `documents`, `standards` |
| [`functional`](https://github.com/memoarchitect/memo/tree/main/packages/functional) | Layer | Functions, functional flows, scenarios and exchanges | `operational` |
| [`logical`](https://github.com/memoarchitect/memo/tree/main/packages/logical) | Layer | Systems, components, interfaces, states and behavior trees | `functional` |
| [`implementation`](https://github.com/memoarchitect/memo/tree/main/packages/implementation) | Layer | Software, SOUP, hardware and user interface | `logical` |
| [`realization`](https://github.com/memoarchitect/memo/tree/main/packages/realization) | Layer | Deployment, physical parts and middleware | `implementation` |
| [`architecture`](https://github.com/memoarchitect/memo/tree/main/packages/architecture) | Spans the layers | Stakeholders and concerns, design decisions and variants | `realization` |
| [`requirements`](https://github.com/memoarchitect/memo/tree/main/packages/requirements) | Discipline | Needs, requirements and what they are derived from | `operational` |
| [`risk`](https://github.com/memoarchitect/memo/tree/main/packages/risk) | Discipline | Hazards, harms, risk controls, FMEA, essential performance and post-market surveillance | `diagrams`, `documents`, `standards` |
| [`cybersecurity`](https://github.com/memoarchitect/memo/tree/main/packages/cybersecurity) | Discipline | Assets, threats, attack paths, controls and vulnerabilities | `implementation`, `requirements`, `risk`, `verification` |
| [`human-factors`](https://github.com/memoarchitect/memo/tree/main/packages/human-factors) | Discipline | Critical tasks, use errors and hazard-related use scenarios | `operational` |
| [`verification`](https://github.com/memoarchitect/memo/tree/main/packages/verification) | Discipline | Test workflows, cases, evidence and coverage | `functional`, `requirements` |
| [`assurance`](https://github.com/memoarchitect/memo/tree/main/packages/assurance) | Spans the disciplines | Traceability rules, quality gates, change control, releases of regulated devices and clinical evaluation | `architecture`, `cybersecurity`, `human-factors` |
| [`extension-clinical`](https://github.com/memoarchitect/memo/tree/main/packages/extension-clinical) | Domain | The clinical level of work, procedures, indications and instruments | `extension-anatomy-base`, `operational` |
| [`extension-anatomy-base`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-base) | Domain | `AnatomyEntity`, the root of all anatomy | `core` |

On npm each name starts with `@memoarchitect/`, and on Sysand with `memoarchitect/memo-`.

## The rules between packages

- **A layer builds on the layer before it.** The functional layer uses the operational one, and never the other way round.
- **A layer never uses a discipline.** A discipline can name an element of a layer. A critical task is in human factors, and the step it specializes is in the operational layer.
- **The foundation knows no layer.** `documents` and `diagrams` say what a document section or a diagram type is. Each layer and discipline brings its own document templates, viewpoints and diagram types.
- **`architecture` spans the layers, and `assurance` spans the disciplines.** What belongs to one layer or one discipline only is in its own package.

[Moving to 2.0](../reference/stability.md#moving-to-20) lists what moved from its place in 1.2.

**Every definition is in one package only.** If two packages declared the same type, a model that uses both would have two different types with one name. A package that needs a type from another one builds on that package, and `memo::*` makes all of them available together.

The [SysML v2 Library for AADL](https://github.com/Systems-Modeling/SysML-v2-AADL-Release) is in `implementation`, unmodified, because software processes, threads and ports build on it. The `realization` package uses it from there, for processors, memory and the binding of software to them. The logical layer does not know it.

CI compiles each package with only the packages it builds on. A package that uses one it does not list fails there.

## What stays outside

| Package | Why |
| --- | --- |
| The [anatomy packages](../ontology/extensions/anatomy.md) | They hold more than 100,000 structures. Add the body systems your model uses. A check in the repository keeps them out of the one import |
| `methodology-default` | A project chooses its methodology |
| `tools` | It is a program, not a model |

## Use one package alone

Install the package and import what you use. Its README names the first import:

```bash
npm install @memoarchitect/risk
```

```sysml
private import memo_assurance_risk::*;
```

To add your own types, specialize one of the package's types in a package of your own. See [Create an extension](../ontology/extensions/authoring.md).

## Names that several packages share

Some groups have a part in several packages. The value lists are one: `memo_core_enumerations_risk` has the ones of the risk package. `memo_core_enumerations` brings all parts together and comes with `@memoarchitect/ontology`. A project can import either. A package that builds on part of MEMO imports the part, because the combined name needs the whole ontology.
