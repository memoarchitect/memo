# GPCA context and use

!!! abstract "Running example"

    Every chapter in this walkthrough uses the same device: the **GPCA infusion pump**, a
    patient-controlled analgesia pump. The complete model is
    [memo-gpca-example](https://github.com/memoarchitect/memo-gpca-example),
    and its architecture description is the
    [GPCA case study](../case-studies/gpca/index.md). Each chapter shows the
    same device one level further down, so the vocabulary accumulates rather
    than restarting.

## Scope

*Who is involved, where does the work happen, and what is the device for?*

GPCA records its intended use, participants and hospital setting before describing therapy scenarios. These records establish the population, training and conditions used by the requirements and analyses.

MEMO separates two roles that are often conflated. Someone *holds a need* the
device must address, and someone *interacts with* the device. `HeldBy` identifies whose need it is.
A device user is a `User`.
Native `actor` connects that user to a use case. The same person frequently occupies both roles, and
the model relates the two rather than merging them into one element.

## Starting information

Review the stated purpose, population, setting and assumptions with the relevant clinical and engineering staff. These inputs need an identified source; their position at the start of the model does not establish that they are correct.

## Assumptions and constraints

The GPCA model records the following. The scenarios and analyses use this stated context.

| | Value in the running example |
| --- | --- |
| Care setting | Acute-care hospital ward and post-anaesthesia care unit |
| Environment | Indoor, mains power with battery backup, pole or bed-rail mounted |
| Patient population | Adult in-patients under clinical supervision |
| Mobility | Fixed location; the device is not ambulatory |
| Jurisdiction | Generic FDA/EU reference model |
| Classification | FDA Class II infusion pump; IEC 62304 software safety class C |

The exclusions matter as much as the inclusions. Because the device is not
ambulatory, the model carries no transport use context; an earlier `UC-002` was
removed for that reason. Because the population is adult in-patients, no
paediatric dose logic appears in later chapters. A programme that needs those
cases alters them here, not in the architecture.

## Records in the model

### Intended use

`IntendedUse` states what the device is for. Several standards use this single element.
It is a requirement because it states the top obligation from which the design inputs derive.
It does not represent a structural part.

```sysml
requirement gpcaIntendedUse : IntendedUse {
    @MemoIdentity { :>> providedId = "IU-001"; :>> shortDescription = "Patient-controlled analgesia infusion of prescribed opioid analgesics."; }
    doc /* The GPCA pump delivers a prescribed analgesic drug intravenously at a programmed basal rate, supplemented by square boluses delivered automatically at programmed intervals and by patient-requested bolus doses, subject to lockout intervals and maximum-dose limits. */
    attribute :>> indication = "Management of acute post-operative or chronic pain requiring titrated intravenous opioid analgesia.";
    attribute :>> contraindication = "Patients unable to comprehend or operate the bolus request mechanism; drugs without safe-value records in the hospital pharmacy database.";
    attribute :>> patientPopulation = "Adult in-patients under clinical supervision.";
    attribute :>> clinicalBenefit = "Timely, patient-titrated analgesia with lower total opioid consumption than fixed-schedule dosing.";
    attribute :>> regulatoryClassification = "FDA Class II infusion pump (21 CFR 880.5725); IEC 62304 software safety class C.";
    attribute :>> missionKind = "therapeutic device mission";
    attribute :>> successCriteria = "Drug delivered per prescription; no overdose or undetected under-infusion; every hazardous condition annunciated within its alarm latency budget.";
    attribute :>> operationalContext = "Acute-care hospital ward, fixed (non-ambulatory) location (UC-001).";
    @MemoIdentity { :>> sourceReference = "CITE-001: CriSys GPCA System Requirements (2013), §2.1-2.3 (GPCA overview, system functions, user characteristics)"; }
}
```

### Use context

`UseContext` states where that purpose is exercised. `UC-001` references
`IU-001` through `intendedUseReference`, so the setting is bound to the purpose
rather than recorded alongside it.

### Actors

The GPCA model records five actors, each a `User` carrying an `actorKind` drawn
from a closed value set.

| Actor | `actorKind` | Training level |
| --- | --- | --- |
| `actorPatient` (ACT-001) | `patient` | Instructed on the bolus request button only |
| `actorNurse` (ACT-002) | `clinician` | Trained on programming and alarms |
| `actorPrescriber` | `clinician` | Prescribes the drug and dose regime |
| `actorPharmacist` | `clinician` | Maintains the drug library |
| `actorTechnician` | `technician` | Maintains and services the device |

The `trainingLevel` on `actorPatient` identifies the training assumed for bolus requests. A patient instructed only on one control cannot be assumed to recognise
an alarm condition, and that assumption is inherited by the hazard analysis.

`User` is reserved for humans, because it is the population for which IEC
62366-1 usability engineering is accountable. Use errors, tasks and usability validation attach to a `User`, never an external system.
An `OperationalEntity` represents an external system, device, organization or regulator.
Its `entityKind` records values such as `externalSystem`, `device`, `organization` or `regulatoryBody`. An actor that is neither the device's user nor an entity,
such as a threat, is a `MemoActor`.

### Reasonably foreseeable misuse

This model records misuse with the operational context.
Misuse describes people in a setting rather than a property of the design.
Its ontology type still belongs to the assurance human-factors package.

```sysml
part bolusByProxyMisuse : ReasonablyForeseeableMisuse {
    @MemoIdentity { :>> providedId = "RFM-001"; :>> label = "Bolus request by someone other than patient"; :>> shortDescription = "A caregiver or visitor presses the patient bolus control."; }
    doc /* A person other than the patient activates the bolus request control, bypassing the intended patient self-limiting behavior. */
    attribute :>> misuseContext = "Patient-controlled analgesia in a supervised hospital setting.";
    attribute :>> foreseeableBasis = "Known PCA use pattern represented in the GPCA hazard analysis.";
    attribute :>> affectedUseContext = "UC-001";
    @MemoIdentity { :>> sourceReference = "CITE-004: GIP Hazard Analysis v1.0 (2009), §2.4.8; CITE-005: Open PCA ISO 14971 risk analysis, bolus-by-proxy event"; }
}
```

`RFM-001` describes bolus by proxy. It is included because a person other than the patient can operate the request button, changing the assumed use conditions. Follow that record into the related use-error and risk analyses.

## Links to the next chapter

The use-case chapter takes the actors and the use context and asks what those
people are trying to achieve. It inherits:

- the five actors, as parties that can initiate or participate in a use case;
- `UC-001`, as the setting in which every use case is performed;
- `IU-001`, as the purpose each use case must serve;
- `RFM-001`, as a known deviation the later scenarios must account for.

Consistency between these records is expressed by typed relationships rather than
by narrative. An actor is bound to a use case natively, as its `actor`; a use
context applies to what it governs by `AppliesInContext`.

[Next: Use cases](use-cases.md)
