# Connected Patient Monitor

The model describes a bedside monitor, gateway and clinical data repository. Measurements pass between these components through typed ports and exchanges. A trust boundary identifies the change in security assumptions at the hospital-network connection.

Read the interfaces and flows to follow the measurement path, then inspect `CrossesTrustBoundary` to see which connection crosses the boundary. The example concentrates on logical interaction and security context; it does not supply a complete operational or deployed device model.

[Open the source model](https://github.com/memoarchitect/memo/tree/main/examples/connected-patient-monitor).

## Follow the measurement and the boundary

The bedside monitor produces the measurement. Its output item and the gateway's input item subset `spo2Item`, giving both ends the same measurement meaning. The named `exSpo2ToGateway` flow connects those item features. The diagram shows the surrounding component connectors; the source gives the flow's exact port/item path.

The gateway's hospital-side port connects to the repository through `ifHl7Feed`, a `SoftwareInterface` specifying the protocol and security criticality. `tbHospitalEdge` is a separate record. `CrossesTrustBoundary` points from that boundary to the interface it qualifies.

Inspect the `codes` reference on `spo2Item`: it identifies the terminology entry used for the measurement. Then inspect the boundary link. The measurement's meaning and the security assumptions at the network edge are separate records even though they concern the same data path.

[![Connected elements in this example](../assets/ontology/example-connected-patient-monitor.svg){ .memo-presentation-graphic }](../assets/ontology/example-connected-patient-monitor.svg)

### Read the declarations

These excerpts are included from the repository model. They show selected declarations, not a standalone file; the source link above opens the full model.

```sysml
--8<-- "docs/_snippets/examples/connected-patient-monitor.sysml"
```

<a id="where-this-sits-in-memo"></a>

## Model coverage

| Part of the ontology | Definitions it uses | Reference |
| --- | --- | --- |
| Logical | `LogicalComponent`, `LogicalExchangeItem`, `LogicalPort`, `System` | [Logical](../ontology/logical.md) |
| Cybersecurity | `TrustBoundary` | [Cybersecurity](../ontology/cybersecurity.md) |
| Views and methodology | `MemoInternalBlockView`, `ModelMethodBinding` | [Views and methodology](../reference/areas/viewpoints.md) |

**MEMO relationships it uses:** `CrossesTrustBoundary`, `LogicalConnector`, `LogicalTransfer`, `SoftwareInterface`. See [Relationships](../reference/building-blocks.md#relationships) for what each one claims and which ends are legal.

**Native SysML relationships it uses:** `flow`, `expose`.

**Architecture layers it does not populate:** operational, functional, implementation, realization.
