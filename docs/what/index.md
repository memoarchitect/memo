# What is MEMO

MEMO is the **Medical Engineering Modeling Ontology**, a SysML v2 model library for medical-device engineering. A project imports the library and uses its definitions to describe a device, its use, requirements, risk analyses and verification records.

MEMO specializes SysML constructs rather than introducing a separate modeling language. For example, `SystemFunction` is an action definition, `LogicalComponent` is a part definition, and `Requirement` is a requirement definition. Their properties record information relevant to those engineering concepts. Typed relationships define which kinds of elements can be connected and what the connection means.

A project can specialize these definitions in its own packages. It can also select a methodology, which determines the included library packages and applicable rule policies. Viewpoints specify how model content is selected and presented for particular stakeholders and concerns.

[![MEMO architecture layers and cross-cutting assurance disciplines](../assets/memo-architecture-assurance-v-model.png)](../assets/memo-architecture-assurance-v-model.png){ .memo-zoomable aria-label="Open the MEMO architecture and assurance V-model" }

The diagram locates the five architecture layers and the assurance disciplines. The [ontology guide](../ontology/index.md) explains each layer and discipline, including the elements it contains and their use.

## What MEMO adds to SysML v2

SysML v2 provides general modeling constructs. MEMO specializes those
constructs for medical-device engineering:

| SysML v2 capability | MEMO specialization | Engineering use |
|---|---|---|
| parts, actions, requirements, items, and ports | medical-device domain definitions with required properties | represent users, scenarios, functions, components, hazards, controls, products, verification, and evidence consistently |
| `connection def`, `allocation def` | typed relationships such as `Mitigates`, `ControlImplementedBy`, `RealizedBy`, and `DeployedOn`, used where SysML's own relationships (`allocate`, `satisfy`, `perform`, `subject`) would lose a meaning a medical-device argument needs | record the engineering claim and constrain the element types at each endpoint |
| constraints | closure, coverage, lifecycle, quantitative, and ontology-consistency rules | evaluate whether required model paths and conditions are complete |
| views and viewpoints | architecture and assurance review viewpoints | select relevant facts from the same model for different engineering roles |
| packages and imports | a versioned public medical-device library | reuse the ontology across device projects and project-specific extensions |

![A need motivates a use case, and a workflow realizes it. A functional flow step subsets a system function. The function is allocated to a logical component. A verification case names the function as its subject and produces evidence.](../assets/ontology/relationship-sentences.svg){ .memo-presentation-graphic }

<a id="the-mental-model"></a>

## Using definitions in a project

A project creates its own named elements using the imported definitions. An allocation can connect a project function to its responsible component. A satisfaction relationship can identify the design intended to meet a requirement. A verification case can identify the requirement or design element being checked.

The relationships carry different information. Moving a function to another component changes its allocation. Revising a test method changes the verification case. Neither edit changes the requirement unless its specified behavior also changes. Keeping these records separate makes their individual changes identifiable during review.

## Scenario-driven modeling

A scenario describes one path through operational work: a series of actions. Its workflow says what starts the work, what must hold before and after it and what should come out; an alternate path adds what makes it differ. It provides the context for analyzing system behavior and possible failures. A bolus request during an active lockout, for example, requires a different response from a request after the lockout expires.

![A use case has supporting workflows. A workflow has nominal and alternate scenario paths, including exceptions. Each scenario uses the functions needed for its path.](../assets/scenario-driven-modeling.png){ .memo-presentation-graphic }

### The reading path

For a new operational model, the following order introduces the required context before the device behavior:

1. **Use case** — what the work being modeled must achieve.
2. **Workflow** — the analysis of the clinical or operational work that supports
   that use case: its context, resources and alternative paths.
3. **Operative scenario** — one concrete nominal or alternate path through
   the workflow, including exception and recovery paths.
4. **Functions** — what the system has to do on that path, reached through its
   activities and functional flows.
5. **Architecture and assurance** — the logical and implemented
   responsibilities, requirements, risks, controls, verification, and evidence
   connected to those functions.

Consider an infusion pump. “Deliver a bolus dose” is a use case. The workflow has a nominal path.
It may also have an alternate path for a prescription change during therapy.
An exception path handles an occlusion during delivery. The occlusion scenario identifies the participants, therapy state and required response to the blockage. Risk controls and verification cases can then refer to that particular path.

The same operational description can be used when comparing mechanical, electronic and software implementations. Existing projects can also begin with available design information and add the operational links as the model develops.

| Concept | MEMO definition | Package |
|---|---|---|
| Use case | `UseCase` | `use_cases` |
| Workflow | `Workflow` | `workflows` |
| Scenario | `ClinicalScenario`, `OperativeScenario` | `scenarios` |
| Step on a path | `ClinicalStep`, `OperativeAction` | `activities` |

## Architecture and assurance

Use the [Architecture](../ontology/architecture/index.md) section to choose a
layer, and [Assurance](../ontology/assurance/index.md) to choose a discipline.
Those pages explain the elements within each area. The following sections describe relationships used across the model.

<a id="functions-are-the-traceability-hub"></a>

## Connecting functions to design and verification

Functions can be allocated to logical components, identified as satisfying requirements, and named as verification subjects. A functional-flow step can reuse a function at a particular position in a scenario. These links let an analysis distinguish the reusable behavior from the conditions under which it is performed.

![A system function satisfies a requirement. A functional flow step subsets the function. A logical component with a failure mode receives the function allocation. A verification case names the function as its subject and produces evidence.](../assets/ontology/function-relationships.svg){ .memo-presentation-graphic }

### Read each relationship by its meaning

| Relationship | Reads as |
|---|---|
| `Motivates` | a need motivates a use case |
| `RealizesUseCase` | an operational workflow realizes a use case |
| nesting and `#refinement` | an operative scenario is a path nested in its workflow, refining its use case |
| `action step :> fn` in a `FunctionalFlow` | a functional flow performs a system function at one step |
| `satisfy req by x` | a requirement is satisfied by a design element |
| `allocate fn to c` | a function is allocated to a responsible architecture element |
| `HasFailureMode` | an architecture element has a failure mode the FMEA analyses |
| `IdentifiesHazard` | an analysis identifies a hazard |
| `Mitigates` | a risk control mitigates a hazard or other risk element |
| `ControlImplementedBy` | a risk control is implemented by a design element |
| a verification case's `subject` | a verification case checks the element named as its subject |
| `ProducesEvidence` | a verification case produces evidence |

The lowercase forms are SysML's own relationships; the capitalised ones are
MEMO's. The relationship graph supports traversal in either direction. A
reviewer can ask:

- *Which operational path needs this function?*
  Follow its functional flow steps to the flow and scenario.
  Then follow the links to the workflow and use case.
- *Which part is responsible for it?* Follow its `allocate` into the logical
  architecture, and `RealizedBy` into the implementation.
- *What could go wrong with it?* Follow `HasFailureMode` into safety analysis
  and onward to hazards and controls.
- *How do we know it works?* Find the verification cases that name it as their
  `subject`, and follow `ProducesEvidence` to the resulting record.

When a function changes, the same graph identifies the affected requirements,
responsible components, analyses, hazards, controls, verification cases, and
evidence. A reviewer must still assess which of those connected elements is affected by the particular change.

## Project elements and relationships

For an initial model, select one scenario and describe its participants, actions and required system behavior. Add the functions, component allocations and requirements needed to explain that scenario. Then add the relevant risk analysis, controls and verification records.

This limited scope gives the team a model it can review in detail. For example, the team can check whether every system-performed action has an identified function and whether a critical function has an applicable verification case. Expand the model when the team understands how these records are maintained and reviewed.

The [operational](../ontology/operational.md), [functional](../ontology/functional.md) and [assurance](../ontology/assurance/index.md) pages explain how to write these elements and relationships.

## Model, viewpoint, and view

The **model** is the project’s engineering description. Its architecture
records operational intent, scenarios, required behavior, design, and
realization. Its assurance records requirements, hazards, controls,
verification, and evidence. Typed relationships connect the two.

A **viewpoint** is a reusable specification for documenting that model in the
sense used by ISO/IEC/IEEE 42010. It identifies the stakeholders and concerns
being addressed, the model elements and relationships to select, and the forms
of presentation to use.

A **view** is the project-specific documentation produced for a viewpoint. A
view can contain diagrams, tables, and explanatory text. For example, a risk
view can combine hazards, controls, implementing components, verification
cases, and evidence from the same model.

![The engineering model contains project facts and relationships. A viewpoint specifies how those facts are selected and presented; a conforming view documents the project model with diagrams and text.](../assets/model-viewpoint-view.svg){ .memo-presentation-graphic }

Viewpoints operate over the complete engineering model. Each viewpoint can
select facts from any architecture layer or assurance discipline without
changing where those facts are defined.

## Methodology selects the layers and modules

A MEMO methodology is a named inclusion set. It selects the architecture layers
and ontology modules that a project will use.

| Inclusion | What the methodology's package imports | Example |
|---|---|---|
| **Architecture layer** | the layer's package, which publicly imports every package in the layer | `public import memo_architecture_operational::*;` |
| **MEMO module** | a specific public ontology package | `public import memo_assurance_safety_risk::*;` |
| **Extension** | the extension's facade, which publicly imports all of its packages | `public import memo_extension_clinical::*;` |
| **External module** | any package made available to the project alongside MEMO | `public import facility_extension::*;` |

There is one inclusion mechanism, and it is SysML's own: a **public import**.
A methodology selects what the package that declares it publicly imports, and a
public import passes on whatever the imported package publicly imports in
turn. A project binding selects a methodology and adds to its selection the
same way, by publicly importing packages in the package that declares the
binding. A private import makes names visible to the importing package and
selects nothing.

## How the parts work together

![A methodology selects the ontology layers and modules available to a project. The project uses those definitions to build one architecture and assurance model. Viewpoints select content from that model and organize it into project views.](../assets/memo-project-structure.svg){ .memo-presentation-graphic }

Imports determine which definitions are available to the project. The project declares its device model using those definitions. Views select content from that model according to their viewpoints, without creating separate copies of the selected elements.

## Continue from here

- Use the [first-model tutorial](../tutorials/first-model.md) to build a
  scenario-driven model step by step.
- Use [How-to Guides](../how-to/index.md) for installation, imports, project
  specialization, and specific modeling tasks.
- Use [Reference](../reference/index.md) for exact definitions, properties,
  and legal relationship endpoints.
