# GPCA — Viewpoints

A viewpoint specifies the conventions used to construct and interpret a view. In MEMO, `MemoViewpoint` records the intended stakeholders, framed concerns, lifecycle stage and presentation information. A project's view references the viewpoint it follows.

GPCA's diagram views reference the ten viewpoints listed below. Use the table to identify the audience and concerns for each presentation before opening its views.

## The ten viewpoints in use

| Viewpoint | Purpose | Audience | Concerns framed | Stage |
|---|---|---|---|---|
| `contextViewpoint` | Communicate operational context and boundaries | System architect | Safety, Interoperability | Context |
| `operationalViewpoint` | How actors interact and which capabilities they invoke | Project lead, System architect | Performance, Interoperability | Context |
| `functionalViewpoint` | Functional decomposition and behavior | System architect | Safety, Performance | Architecture |
| `logicalArchitectureViewpoint` | Logical decomposition | System architect | Safety, Performance | Architecture |
| `softwareViewpoint` | Software architecture for IEC 62304 | Software architect | Safety, Reliability | Architecture |
| `physicalViewpoint` | Physical realization and interconnections | Hardware engineer | Reliability, Interoperability | Architecture |
| `requirementsViewpoint` | Requirements decomposition and traceability | Regulatory engineer, System architect | Regulatory, Safety | Requirements |
| `riskViewpoint` | Safety risk chains and controls | Safety engineer | Safety, Regulatory | Risk |
| `cybersecurityViewpoint` | Cybersecurity design, threats, cyber risk posture | Security engineer | Cybersecurity, Privacy, Safety | Risk |
| `verificationViewpoint` | V&V coverage against requirements | Verification engineer | Safety, Regulatory | Verification |

## Viewpoints defined but not used by GPCA diagrams

The ontology also defines `usabilityViewpoint` (usability engineer, safety
engineer — usability and safety concerns) and `clinicalViewpoint` (clinical
engineer, regulatory engineer — safety and clinical concerns). GPCA holds the
underlying content — use errors, foreseeable misuse, intended use, use context
— but no *diagram* view currently names either viewpoint. That content reaches
reviewers through the document views instead.

These concerns therefore have no diagram viewpoint in the example. Review their document views to determine how they are currently addressed.

## Default view kind

A cataloged viewpoint declares its default SysML v2 view kind.
The reviewer can therefore see the expected diagram form before opening a view. From `memo_viewpoints_catalog`:

| Viewpoint concern area | Default view kind |
|---|---|
| Model content | `browser` |
| System context, use cases | `general` |
| Clinical workflow, operative scenario, functional flow | `actionflow` |
| Functional / logical architecture, decomposition | `general` |

Resolution supplies a *default*, not a constraint.
`logicalArchitectureViewpoint` governs five GPCA views with four different view kinds.
Those forms answer different logical-architecture questions.

## Reading a viewpoint declaration

```sysml
--8<-- "src/architecture/logical/viewpoints/logical/logical_viewpoint.sysml"
```

Use declarations like this one as the source for the table above.
When a declaration changes, update its table entry.

Continue to [Views](views.md).
