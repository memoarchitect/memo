# Relationships

A relationship records how two model elements are related. For example, `Mitigates` connects a risk control to an element of the risk analysis, while `ControlImplementedBy` identifies the design implementing that control. The first link identifies the intended risk reduction; the second identifies where the measure is implemented. Neither establishes that the measure is effective without an appropriate assessment.

![Relationships state engineering claims: need to use case, function to logical component, verification case to evidence.](../assets/ontology/relationship-sentences.svg)

## Relationship families

MEMO defines typed relationships across operational, architecture, assurance,
and product domains. The chart shows representative pairs in the direction
declared by the ontology:

![Representative typed relationships across MEMO domains](../assets/ontology/traceability-backbone.svg)

<a id="high-value-traceability-links"></a>

## Common relationships

Most links between architecture layers are **native SysML v2**. MEMO adds its own
typed relationship only where the native form would lose meaning a
medical-device argument needs. The [layer and discipline pages](../ontology/index.md) explain the relationships in context. The [SysML reference](../sysml-api/index.md) gives their exact declarations and endpoint types.

| Write | From | To | Use it to say… |
|---|---|---|---|
| `actor` (native) | User | UseCase | This user pursues the use case |
| `Motivates` | Need | UseCase | This need is why the use case exists |
| `RealizesUseCase` | Workflow | UseCase | This organized work realizes the use case |
| `perform` (native) | User or system | Step | This person or system does this step |
| `Uses` (written as `instruments` on the step) | Step | Instrument or other resource | This step uses this thing |
| `perform` (native) | Action or UI action | Function or scenario | This action carries out that behavior |
| `allocate` (native) | Function | Component | This component is responsible for this behavior |
| `allocation … : RealizedBy` | Logical component | Hardware or software | This implementation realizes that logical block |
| `#refinement dependency` (native) | Realizing element | Realized element | This element realizes that one, wherever no more specific relation is declared |
| `allocation … : PackagedIn` | Software element | Deployment unit | The unit includes this software |
| `allocation … : DeployedOn` | Deployment unit | Processing node | The unit is installed on this node |
| `allocation … : RunsOn` | Software component or runtime environment | Runtime environment or processing node | This host executes the component or environment |
| `connection … : ContainsPart` | Board or assembly | Node or other part | Physical containment, where the part is not nested |
| `DerivesFrom` | Need, risk, threat, or other driver | Requirement | This requirement exists because of this driver |
| `satisfy` (native) | Requirement | Design element | This design element satisfies the obligation |
| `Mitigates` | Risk control | Hazard or vulnerability | This control reduces this risk item (`mitigationKind`) |
| `ControlImplementedBy` | Risk control | Design element | This element implements the control |
| `CommitsUseError` / `Causes` | Task / use error | Use error / hazard | The use-related risk path |
| `subject` (native) / `Validates` | Verification case / claim, use case, or task | What it checks / validation case | This case checks the claim |
| `ProducesEvidence` | Verification or validation case | Evidence | This activity produced this evidence |

The ontology includes more specialized links for cybersecurity, FMEA, fault
trees, lifecycle change, interaction, and document views. These `connection def`s and deployment `allocation def`s specialize `MemoRelationship` and declare typed ends.
Their definitions live in `src/foundation/core/relationships/` and the owning domain packages.

Before you define a `connection def`, check whether SysML v2 already supplies the construct.
`flow`, `bind`, `actor`, `succession` and nesting are native constructs.
A replacement edge can suppress the checks that the native construct performs. See
[Naming and native constructs](../reference/naming-and-native-constructs.md) for
the corpus-first rule, the native-construct lookup table, and the
`allocation … : DeployedOn allocate …` extension pattern.

## Direction matters

Write the relationship so its endpoint roles read as a sentence:

[![The risk control measure is the source of Mitigates. The hazard is its target.](../assets/modeling/mitigation-direction.svg){ .memo-presentation-graphic }](../assets/modeling/mitigation-direction.svg)

```sysml
connection : Mitigates
    connect rcReAnnunciate to hzUndetectedDeviation;
```

This reads: “`rcReAnnunciate` mitigates `hzUndetectedDeviation`.” A connection
binds its ends by position, so the source end comes first.

## Typed references

Where an element holds a reference—a flow's start function, an exchange's
endpoints, an instance's definition—MEMO uses typed `ref`s. The tool resolves
the reference, and the conformance rules (`rules/ontology`) can check it.
Path-like labels (`sourcePortPath`) serve as descriptive annotations for
external tool round-trips.

## Prefer semantic links over generic traces

A generic trace only says two records are related. A semantic relationship
says how they are related and enables stronger validation. Use a generic trace
only when no stable, more precise relationship exists, and record the
rationale.
