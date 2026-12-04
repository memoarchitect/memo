# Elements

Select a definition according to the information the element must contain and the relationships it needs. For example, an alerting function describes behavior, while a response-time requirement specifies a limit on that behavior. They can be related through satisfaction, but they need separate records because the design and specified limit can change independently.

![Visual element-selection guide](../assets/element-selection-guide.svg)

## Selection guide

| You are recording… | Prefer… | Avoid… |
|---|---|---|
| A person who uses the device | `User`, the only human actor type; another party is an `OperationalEntity` | A component named “User” |
| A user outcome | `Need` (needKind: stakeholder) | A premature software requirement |
| A measurable system obligation | `Requirement` (`requirementType = RequirementTypeKind::system`) | A vague function name |
| A transformation | `SystemFunction` | A component unless responsibility is the point |
| A solution-independent responsibility | `LogicalComponent` | A vendor-specific hardware part |
| Implemented software | `SoftwareComponent`, `SoftwareModule`, or `SoftwareDeploymentUnit` | A generic logical component |
| A potential source of harm | `Hazard` | A failure mode or harm |
| A design measure that reduces risk | `RiskControlMeasure` | A requirement with no risk link |
| A testable assurance activity | `VerificationCase` | An evidence file by itself |
| A test result or approved record | `MemoEvidence` | An unstructured URL |

## Definition versus usage

MEMO provides definitions such as `Requirement`, `Hazard` and `LogicalComponent`. A project declares usages typed by these definitions. In the following example, `reqOcclusionAlarm` is the usage name and `Requirement` supplies its properties. The `requirementType` value classifies it as a system requirement:

```sysml
requirement reqOcclusionAlarm : Requirement {
    @MemoIdentity {
        :>> providedId = "REQ-042";
        :>> label = "Occlusion alarm";
    }
    attribute :>> requirementType = RequirementTypeKind::system;
    doc /* The pump shall issue a high-priority alarm after detecting occlusion. */
}
```

When to declare a definition of your own rather than a usage — and where it
belongs — is settled by
[Definition, usage, and context](../reference/definition-usage-and-context.md).

## Naming pattern

Use three complementary names:

- the SysML usage name (`reqOcclusionAlarm`) for references;
- a stable engineering identifier (`REQ-042`) for lifecycle continuity;
- a short human name (`OcclusionAlarm`) for views and tables.

Keep the full normative claim in `doc` or the appropriate descriptive
attribute. Do not force a sentence into the usage name.

## One element, one principal meaning

Split an element when its clauses have different verification methods,
allocations, safety classifications, or lifecycle states. Keep it together when
splitting would destroy one coherent engineering claim.
