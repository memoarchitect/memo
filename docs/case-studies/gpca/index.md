# GPCA Pump

The Generic Patient-Controlled Analgesia pump is the repository's complete
reference model, under
[`examples/gpca-pump`](https://github.com/memoarchitect/memo/tree/main/examples/gpca-pump).
It is the one model in MEMO that is documented as a full architecture
description in the sense of ISO/IEC/IEEE 42010.

!!! info "This is a case study, not a starter"
    Do not copy GPCA to begin a project. It is a model to *read*: pick a
    review question, open the viewpoint that frames it, and follow the links.
    For a starting point use the [tutorials](../../tutorials/index.md).

## What the device is

A PCA pump delivers an opioid analgesic on a prescribed basal rate while
letting the patient request additional boluses within programmed limits. The model examines dose limits, lockout, alarm handling and the behavior needed during normal therapy and faults.

## Where the design comes from

GPCA is not invented for MEMO. It is a safety-research platform developed
openly so that academia, industry, and the FDA could discuss infusion-pump
safety on a shared, non-proprietary design. MEMO's model uses those public artifacts as its source.
Elements cite them through `sourceReference`.
The mode-state view includes the CriSys mode hierarchy.

| Cited artifact | Public source |
|---|---|
| GPCA System/Safety Requirements (2013) and GPCA reference models | University of Minnesota CriSys (Critical Systems) group — <http://crisys.cs.umn.edu/gpca.shtml> |
| Generic Infusion Pump (GIP) project and reference models, developed with FDA/CDRH | University of Pennsylvania PRECISE Center — <https://rtg.cis.upenn.edu/gip/> |
| GIP Hazard Analysis v1.0 (Arney et al., 2009) — the hazard taxonomy behind `gpca_risk` | Published via the GIP project page above (UPenn technical report) |
| Related open PCA-pump requirements work | Kansas State SAnToS Open PCA Pump project — <https://openpcapump.santoslab.org> |

## The architecture description

| 42010 concept | Where it is |
|---|---|
| Stakeholders and concerns | [Stakeholders & Concerns](stakeholders-concerns.md) |
| Architecture viewpoints | [Viewpoints](viewpoints.md) — 10 in use |
| Architecture views | [Views](views.md) — 26 in total |
| Correspondences | [Correspondences](correspondences.md) |

## How to read the model

Follow the [bolus-lockout source walkthrough](../../examples/gpca-walkthrough.md#meet-the-model-through-one-scenario) to trace one request through the model. The [design walkthrough](../../layers/index.md) explains the context, functions, requirements and assessment in separate chapters.

## The mode hierarchy

The top-level mode machine
(`VIEW-BHV-001`), reproducing CriSys §4.1 Fig 4.1:

```mermaid
stateDiagram-v2
    [*] --> OFF
    OFF --> ON
    state ON {
        IDLE --> THERAPY
        state THERAPY {
            PAUSED --> ACTIVE
            state ACTIVE {
                BASAL
                SQUARE_BOLUS
                PATIENT_BOLUS
            }
        }
    }
```

The machine has four nested levels, guarded transitions and `Inhibited_*` macro guards.
The renderer supports both [nesting modes](https://memoarchitect.github.io/memo-architect/users/viewpoints-diagrams/).
Reviewers can fold unrelated branches or open one branch as a separate diagram.

## Narrative walkthrough

The longer prose walkthrough — scenario-driven modeling, the citation trail,
and the assurance argument — remains at
[GPCA pump walkthrough](../../examples/gpca-walkthrough.md).
