# Nested Architecture DSM

A small infusion-pump model whose only purpose is to exercise the two matrix
analyses — the Design Structure Matrix and the Traceability Matrix — with a
hierarchy deep enough that expanding and collapsing changes what you see.

## What is in it

| Axis material | Elements | Nesting |
| --- | --- | --- |
| Logical structure | 1 system, 5 subsystems, 12 components | 4 levels (`System → Subsystem → Subsystem → LogicalComponent`) |
| Functional architecture | 18 system functions | 3 levels, four capability trees |
| Requirements | 7 requirements | flat |

Nesting is declared with `Composes`, so both matrices build their trees from
the model rather than from a naming convention.

## What it is set up to show

- **Roll-up.** `Safety monitor subsystem` sits one level deeper than its peers, so
  a collapsed `Control subsystem` row genuinely sums its descendants instead of
  standing in for a single child.
- **Feedback.** `Drive actuator` and `Measure delivered volume` exchange in both
  directions, so a partitioned DSM still shows one real feedback mark rather
  than an empty lower triangle.
- **Cross-tree dependency.** `EnforceDoseLimits → DriveActuator` and
  `SelectPowerSource → DriveActuator` cross capability trees, which is what a
  collapsed matrix rolls into a single number between two capabilities.
- **Asymmetric axes.** Functions on the rows and blocks on the columns, joined
  by `AllocatedTo` — including `MeterFluid → FluidPathSubsystem`, an allocation
  made at subsystem level rather than to one component.
- **A traceability gap.** `Status visibility` is satisfied by nothing, so
  coverage reads under 100% and there is an empty row to author a link into.

## Suggested run

```bash
memo --example nested-architecture-dsm
```

In **DSM**: set rows and columns to `SystemFunction`, dependency to
`exchangesWith`, and switch ordering between *Name* and *Partition* — the
feedback count drops and one mark stays below the diagonal. Then set columns to
the logical kinds and dependency to `allocatedTo` for the allocation view.

In **Traceability**: rows `Requirement`, columns `SystemFunction`, trace via
`satisfiedBy`. Turn on **Edit links** and click the empty `Status visibility` row
to author the missing trace; it is written back to
`model/systems/nested_architecture_dsm/assurance/traceability/traces.sysml`.

## Read in Architect

Open **Books → Therapy Delivery Structure**. Use **Tiles** to find a viewpoint and **Book** to read its sections.
