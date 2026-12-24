# Case Studies

A case study documents a device model through its stakeholders, concerns, viewpoints, views and correspondences.
It names the stakeholders, their concerns, the viewpoints that address those concerns, and the views that conform to the viewpoints.

A tutorial develops a small model in steps. A case study describes the scope and organization of a larger device model.
To explore it:

1. Select a review question.
2. Find the viewpoint that addresses the question.
3. Open the views governed by that viewpoint.
4. Follow the typed links into the catalog.

## Available case studies

| Case study | Device | Coverage | Model |
|---|---|---|---|
| [GPCA Pump](gpca/index.md) | Generic Patient-Controlled Analgesia infusion pump | Complete — every layer populated | [memo-gpca-example](https://github.com/memoarchitect/memo-gpca-example) |
| [Surgical robot](surgical-robot/index.md) | Teleoperated surgical robot | Joint position monitoring, risk control and verification | [Robot in Architect](https://memoarchitect.com/memo-surgical-robotics-example/models/surgical-robotic-system/architect/) |

GPCA is the reference model. The model covers the operational, functional, logical and implementation layers and every assurance discipline.
Use it to study relationships and views relevant to your project; its scope does not define the required scope of every device model.

## How a case study is organized

The GPCA case study documents stakeholders and concerns, viewpoints, views and correspondences on separate pages. Read them in that order to examine whether the selected views address the identified concerns:

| Page | 42010 concept | Answers |
|---|---|---|
| Stakeholders & Concerns | Stakeholder, Concern | Who reviews this model, and what do they need to be convinced of? |
| Viewpoints | Architecture Viewpoint | Which conventions frame each concern? |
| Views | Architecture View | Which views exist, and which viewpoint governs each? |
| Correspondences | Correspondence, Correspondence Rule | How do the views agree with each other, and which regulatory document consumes each? |

The overview page for each case study carries the device narrative — what it
does, where the design came from, and how to read the model.

<a id="why-42010-and-not-just-a-list-of-diagrams"></a>

## Reviewing concern and viewpoint coverage

The viewpoint and concern records explain why a view is included. A reviewer can compare the identified concerns with the viewpoints that frame them, then inspect the views produced under each viewpoint. This makes an unaddressed concern identifiable even when many diagrams have been produced.

MEMO encodes this directly. A viewpoint (`MemoViewpoint`) names its
stakeholders (`memoStakeholders`) and the concerns it frames (`framedConcerns`); a `MemoDiagramView` carries a
`viewpointDefinition` naming the viewpoint it conforms to. The tables summarize declarations in the model and must be updated when those declarations change.

## Adding a case study

A contributed case study should include:

1. a real device with a public or clearly documented design basis, so claims
   can be cited rather than invented;
2. coverage across the layer map, not just structure;
3. views carrying an explicit `viewpointDefinition`;
4. `documentUsage` on views that feed a regulatory document.

Keep the complete model in its own repository. Add a guide under `docs/case-studies/<name>/` and register it in `mkdocs.yml`. Link the guide to the source model and the views under review.
