# GPCA — Correspondences

ISO/IEC/IEEE 42010 calls relations between architecture-description elements **correspondences**.
They can cross views or models.
**Correspondence rules** constrain those relations.
The correspondences identify how elements selected in different views are related.

In MEMO, correspondences are not a separate artifact. They are the typed
relationships in the catalog, and the rules are the validation rules the model
is checked against.

## Correspondence 1 — one element, many views

The same element appears in several views under different viewpoints, and it is
the *same element*, not a copy. The bolus-limit enforcement function is the
clearest case:

| It appears in | Under viewpoint | Answering |
|---|---|---|
| Function Allocation View | Functional | Which component owns it? |
| Logical Architecture View | Logical architecture | How does it connect? |
| Requirements Traceability View | Requirements | Which requirement does it satisfy? |
| Risk Mitigation Chain View | Risk | Which hazard does it control? |
| V&V Coverage View | Verification | Which test demonstrates it? |

Views should select the existing element. A copied element has a different identity, so its relationships and later updates can differ from the original.

## Correspondence 2 — the assurance chain

The following path connects a hazard to its control, implementing design and assessment records:

```mermaid
flowchart LR
    H[Hazard] --> HS[Hazardous situation]
    HS --> Harm[Harm]
    H --> RC[RiskControlMeasure]
    RC --> Req[Requirement]
    Req --> Fn[Function]
    Fn --> Comp[Component]
    Req --> VC[VerificationCase]
    VC --> Ev[Evidence]
```

The diagram summarizes relationships between the risk, requirements, design and verification records.
Risk owns the hazard and control.
Requirements owns the requirement.
Functional and Logical own the function and component.
Verification owns the verification case and evidence. The relationships connect elements selected by different views, so a review can follow the control from its risk analysis to its assessment records.

## Correspondence 3 — views to regulatory documents

`documentUsage` on a view records which deliverables consume it. Read the other
way, it says which views a document is assembled from:

| Document | Assembled from views under |
|---|---|
| Architecture Description | Context, Operational, Functional, Logical, Physical |
| SDD (IEC 62304) | Functional, Logical, Software, Operational |
| RMF (ISO 14971) | Risk, Cybersecurity, Logical |
| Hazard Analysis Report | Risk |
| Threat Model | Cybersecurity |
| Cybersecurity Risk Assessment | Cybersecurity |
| Usability Engineering File (IEC 62366) | Context, Operational |
| V&V | Verification, Operational |
| Requirements Traceability Matrix | Requirements |
| DHF | Requirements, Physical, Verification, Usability, and the DHF index |
| QMSR | Requirements, Logical, Software, Risk, Cybersecurity, Verification |

When a selected element changes, regenerated views can reflect that change. Documents containing those views need regeneration and review; the model relationship does not update an already issued document.

## Correspondence rules

Review the correspondences for the selected model scope. Check that views select the intended elements, requirements have their source and assessment links, and risk controls identify their implementation and verification.

Model rules can check encoded conditions such as required relationships or permitted endpoint types. The effective rule set depends on the methodology and policies. A successful rule run does not establish that the selected functions, risk estimates or assessment methods are correct.

## Where this leaves the conformance chain

Reading the four pages together:

- 9 concerns identified, of which 7 are framed by a diagram viewpoint.
- 10 viewpoints in use, each with a declared audience.
- 17 diagram views, each naming its viewpoint; 9 document views.
- Usability and Clinical concerns reach reviewers only through document views.

Usability and Clinical concerns therefore lack a diagram viewpoint in this example. The listed document views provide their current presentation.
