# Connected Patient Monitor

The model describes a bedside monitor, gateway and clinical data repository. Measurements pass between these components through typed ports and exchanges. A trust boundary identifies the change in security assumptions at the hospital-network connection.

Read the interfaces and flows to follow the measurement path, then inspect `CrossesTrustBoundary` to see which connection crosses the boundary. The example concentrates on logical interaction and security context; it does not supply a complete operational or deployed device model.

[Open the source model](https://github.com/memoarchitect/memo/tree/main/examples/connected-patient-monitor).

<a id="where-this-sits-in-memo"></a>

## Model coverage

| Part of the ontology | Definitions it uses | Reference |
| --- | --- | --- |
| Logical | `LogicalComponent`, `LogicalExchangeItem`, `LogicalPort`, `System` | [Logical](../ontology/logical.md) |
| Cybersecurity | `TrustBoundary` | [Cybersecurity](../ontology/cybersecurity.md) |
| Views and methodology | `MemoDiagramView`, `ModelMethodBinding` | [Views and methodology](../reference/areas/viewpoints.md) |

**MEMO relationships it uses:** `CrossesTrustBoundary`, `LogicalConnector`, `LogicalTransfer`, `SoftwareInterface`. See [Relationships](../reference/building-blocks.md#relationships) for what each one claims and which ends are legal.

**Native SysML relationships it uses:** `flow`, `expose`.

**Architecture layers it does not populate:** operational, functional, implementation, realization.
