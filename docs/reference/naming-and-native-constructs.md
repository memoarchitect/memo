# Naming and native constructs

Use the existing SysML construct when it expresses the relationship you need. Nesting records ownership, `perform` identifies performed behavior, `allocate` assigns responsibility, and `flow` describes a transfer. MEMO definitions add domain-specific types and properties to these constructs.

This page explains naming, relationship selection and the authoring details that affect model interpretation.

## Casing

Use PascalCase for definitions and lowerCamelCase for usages and features. Keywords remain lowercase.

| Kind | Convention | Example |
| --- | --- | --- |
| Definition | PascalCase | `LogicalComponent`, `PhysicalTransfer` |
| Usage or feature | lowerCamelCase | `measurementTask`, `signalIn` |
| Keyword | lowercase | `flow`, `bind`, `allocate` |

Keep an initialism's trailing capitals, as in `DecisionRecordedInADR`. Existing names with suffixes or underscores do not establish a different convention for new declarations.

## Definition names in source

Use the declared type name, such as `DerivesFrom`, in SysML source. Its capitalization is part of the name. The [SysML reference](../sysml-api/index.md) lists the exact names and declarations.

## Check the corpus before defining a `connection def`

Before adding a relationship definition, check the OMG SysML v2 specification and standard library. A new definition should add meaning or properties that the available construct does not provide.

For example, native `allocate` assigns a function to a component. `DeployedOn` specializes allocation to identify software deployment and its allowed endpoints. `Mitigates` records a risk-control relationship that has no equivalent general SysML keyword.

The choice also affects validation. Replacing a native interface with a generic connection can lose interface-specific endpoint checks. Replacing a typed domain relationship with an untyped dependency can lose its declared endpoint types and properties. Review those effects before making either change.

## The extension pattern: type a native relationship

Use a definition of the appropriate SysML kind. A deployment is a typed allocation:

```sysml
allocation runtimeImageDeployment : DeployedOn allocate swImage to node;
```

`DeployedOn` is an `allocation def` based on `Allocations::Allocation`. Its source is a software deployment unit and its target is a processing node. Likewise, `FunctionalTransfer` types a flow and `ComponentExchange` types an interface. `LogicalConnector` types a connection.

`allocate`, `connect`, `flow` and `interface` can therefore retain native semantics while carrying a domain type. A binding can have a name and body but cannot use `: Type`; succession usages also cannot be typed that way. Keep these syntax differences when choosing a representation.

### `flow` transports, `bind` delegates — they are not interchangeable

Use `flow` to describe content transferred between features. Use `bind` when two features identify the same value or occurrence, such as an inner port exposed at an enclosing part's boundary.

A direct boundary delegation uses a binding. If the intervening path has a queue, conversion, protocol or delay to describe, model that behavior and its flows instead. Direction must be interpreted within the owning structure: an enclosing input can supply an inner input when the flow is declared inside that enclosing part.

A binding can retain its own identity and documentation:

```sysml
binding ceOpCmdToTlm bind gpcaSoftware.portOpCmdIn = gpcaSoftware.tlm.portTlmOpCmdIn {
    @MemoIdentity { :>> providedId = "CE-101"; }
    attribute timingSemantics : String = "immediate (same-step delivery)";
}
```

This example describes immediate delegation from the software boundary to the internal module. The binding exposes the internal feature; it does not add processing between the two ends.

<a id="end-names-are-decoration-position-is-the-edge"></a>

### Relationship endpoints

Match each endpoint to the role and type declared by the relationship. `DeployedOn`, for example, places a deployment unit on a processing node:

```sysml
allocation placement : DeployedOn allocate deploymentUnit to processingNode;
```

The deployment unit is the source and the processing node is the target. Check the [relationship declaration](../sysml-api/core/relationships/memo_relationships.md) when the direction is unclear.

<a id="the-relationship-is-the-authority-an-end-must-not-mirror-it"></a>

### Store the relationship once

Author an allocation as an allocation, without also maintaining a writable reference list on either endpoint:

```sysml
allocate lfSensorAcquisition to exSensorVector;   // the mapping, once
```

The allocation identifies both endpoints. A separate reference list on the function or component would repeat the same mapping and could disagree with it. The same principle applies to realization links: record the relationship once.

## Identity, documentation and rationale

Use the native declaration name for source references and native `doc` for its description. `MemoIdentity` can supply a display label or an externally assigned identifier. Domain bases no longer require separate `name` or `description` attributes for that purpose.

Use standard `Rationale` metadata when a relationship needs an explanation:

```sysml
private import ModelingMetadata::*;

connection linkFoo : SomeRelation connect a to b {
    @Rationale {
        :>> text = "…";
    }
}
```

Import `ModelingMetadata::*` to resolve `Rationale`. Inside the metadata body, redefine the member with `:>> text = ...`; this is not an ordinary `attribute` declaration. Standard `StatusInfo` metadata supplies relationship status where needed. Check its declared enumeration rather than treating `ElementStatusKind` values as interchangeable.

<a id="constructs-parse-but-do-not-build"></a>
<a id="the-grammar-bends-to-sysml-never-the-reverse"></a>

## Check the model

The OMG specification defines valid SysML. Check the declarations with a conforming compiler, then check the applicable MEMO rules. These are different checks: valid SysML can still omit an allocation or required trace identified by a model rule.

Command options and compiler configuration belong in the [MEMO Architect CLI Reference](https://memoarchitect.com/memo-architect/cli/commands/).

<a id="what-is-genuinely-memos"></a>

## Domain relationships

MEMO adds relationships for requirements, safety, human factors, cybersecurity and evidence. Examples include `DerivesFrom`, `Mitigates`, `HasFailureMode`, `EstimatedFor`, `AssessedAgainst`, `ProducesEvidence`, `ImpactsSafety` and `CommitsUseError`. Their properties and endpoint types determine when they apply. Use the [relationship reference](building-blocks.md#relationships) for the declarations.

## Do not put rationale above a definition

The API generator publishes the comment block immediately preceding a definition as its description. Put the definition's meaning there. Put package-wide design rationale in the file header so it is not mistaken for one declaration's API documentation.

<a id="source-spelling-versus-model-key"></a>
