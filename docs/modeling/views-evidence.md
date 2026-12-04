# Views and Evidence

A view selects model elements and presents them as a diagram, table or document. Its content depends on the review being performed. A function-allocation review needs functions and responsible components; a risk-control review also needs the relevant hazards, controls and assessment records.

| Review question | Useful view |
|---|---|
| Who and what interact with the device? | System context |
| How does a clinical scenario unfold? | Operational sequence |
| Which functions cooperate for an outcome? | Functional chain |
| Which component owns each responsibility? | Function allocation |
| How are components connected? | Logical or physical interconnect |
| How does a hazard lead to harm and where is it controlled? | Risk chain |
| Which requirements lack tests? | Verification coverage |
| Which software depends on which third-party packages? | Software architecture or SBOM view |

## A view is not a second model

Do not copy elements into diagram-specific packages merely to make a picture.
Reference canonical elements and relationships. Layout metadata may change
without changing engineering meaning.

## Depth is a view decision, not a model decision

A composite state owns substates, and a composite action owns steps. Those ownership relationships belong to the model. The view determines how many levels are displayed initially.

A view's `depth` declares the default display depth. Readers can fold a composite into one box or open it as a separate diagram. These display operations retain the model's ownership hierarchy. Change that hierarchy only when the underlying design decomposition changes.

<a id="evidence-closes-the-loop"></a>

## Recording assessment evidence

A useful assurance path is:

```mermaid
flowchart LR
    Case[VerificationCase] -->|subject| Claim[Requirement, function, or RiskControlMeasure]
    Case -->|ProducesEvidence| Evidence[Evidence]
    Evidence --> Result[Result, version, approval, and location]
```

Record enough metadata to reproduce and review the result:

- procedure and version;
- tested configuration;
- acceptance criteria;
- actual result;
- anomalies or deviations;
- evidence location and approval status.

Use views to expose missing links, then use the underlying model to correct
them.

<a id="continue-the-story"></a>

## Worked example

The [GPCA case study](../case-studies/gpca/index.md) follows this path through a complete reference model.
It connects clinical scenarios, architecture, risk and evidence in an ISO/IEC/IEEE 42010 architecture description.
