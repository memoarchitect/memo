# GPCA — Stakeholders and Concerns

The GPCA architecture description identifies the people reviewing the model and the concerns their views address. It also models the people participating in therapy. These roles serve different purposes: a reviewer uses a view to examine the design, while a clinical actor participates in the device's operational scenarios.

## Stakeholders in the model

MEMO records the reviewing audience on the viewpoint (`memoStakeholders`), and the
people and roles *in the clinical world* as model elements. The two are
different populations and it is worth keeping them apart.

### Reviewing audience

These are the stakeholders the GPCA viewpoints name, each a `MemoStakeholder` definition such as `SystemArchitect`. Each definition identifies a reviewing role; approval responsibilities are determined by the project process.

| Audience | Reads GPCA through |
|---|---|
| System architect | Context, Operational, Functional, Logical, Requirements |
| Safety engineer | Risk |
| Software architect | Software |
| Hardware engineer | Physical |
| Security engineer | Cybersecurity |
| Verification engineer | Verification |
| Regulatory engineer | Requirements |
| Project lead | Operational |

### Clinical actors

These are modeled elements in `gpca_context.sysml`, not reviewers — they
appear *inside* the views:

| Actor | Role in therapy |
|---|---|
| `actorPatient` | Requests boluses within programmed limits |
| `actorNurse` | Programs, starts, and monitors therapy; responds to alarms |
| `actorPrescriber` | Sets the prescription the pump enforces |
| `actorPharmacist` | Prepares and verifies the drug container |
| `actorTechnician` | Services and configures the device |

The model names its intended use (`gpcaIntendedUse`) and context (`hospitalWardContext`).
For IEC 62366, it also records these use errors and foreseeable misuse:

- `ueBolusByProxy`
- `ueMisprogrammedRate`
- `ueWrongDrugLoaded`
- `ueAlarmDisregard`
- `bolusByProxyMisuse`

!!! note "Bolus-by-proxy is modeled twice on purpose"
    It appears as a use error *and* as a reasonably foreseeable misuse. The
    first drives usability engineering; the second drives risk analysis. They
    are different obligations under different standards, so MEMO keeps them as
    separate elements rather than one shared "hazard".

## Concerns

Viewpoints reference `MemoConcern` definitions through `framedConcerns`. `ConcernKind` provides the controlled concern categories. GPCA uses the following concerns:

| Concern | The question it stands for | Framed by |
|---|---|---|
| Safety | Can the device harm the patient, and where is that bounded? | Context, Functional, Logical, Requirements, Risk, Software, Cybersecurity |
| Regulatory | Can we show a reviewer the obligation is met? | Requirements, Risk, Verification |
| Performance | Does it do the job well enough to be clinically useful? | Operational, Functional, Logical |
| Interoperability | Does it behave correctly with what it is connected to? | Context, Operational, Physical |
| Reliability | Does it keep working over its service life? | Physical, Software |
| Cybersecurity | Can it be made to misbehave by an attacker? | Cybersecurity |
| Privacy | Is patient data protected? | Cybersecurity |
| Usability | Will a tired clinician use it correctly? | Usability |
| Clinical | Is the clinical rationale sound? | Clinical |

## Reading the coverage

Check this chain: **each concern has at least one viewpoint, and every viewpoint declares its audience.**
The current model shows two issues:

- *Safety* is framed by seven of the ten viewpoints in use. Those viewpoints examine safety from different parts of the design.
- *Usability* and *Clinical* are declared as concerns and have viewpoints
  defined in the ontology, but GPCA's diagram views do not currently name
  those viewpoints. Their content reaches reviewers through the document
  views instead — the Usability Engineering File is assembled from
  `document_usability_view`. The document views provide their current presentation; the model has no corresponding diagram view.

Continue to [Viewpoints](viewpoints.md).
