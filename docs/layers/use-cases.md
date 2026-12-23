# GPCA use cases

!!! abstract "Running example"

    The **GPCA infusion pump**, continued from
    [Context and use](context.md).

## Scope

*What are those people trying to achieve?*

The use case states what the therapy must achieve and its success conditions. The workflows and scenarios describe how that use case is pursued under nominal, alternate and recovery conditions.

## Starting information

The context chapter recorded the parties, the setting, and the purpose. In brief:

- Five actors, of which `actorPatient` is instructed on one control only and
  `actorNurse` is trained on programming and alarms.
- `UC-001` hospital ward: acute care, mains power with battery backup, adult
  in-patients under clinical supervision, not ambulatory.
- `IU-001` intended use: patient-controlled intravenous opioid analgesia.
- `RFM-001` bolus by proxy, recorded as foreseeable misuse.

A use case is only meaningful relative to these. "Deliver analgesia" means
something different in an ambulatory home-care setting, and the model would
differ from this point onward.

## Assumptions and constraints

Two constraints are introduced here, and both narrow what later chapters may
assume.

**The primary user is the nurse, not the patient.** The patient requests
boluses, but the therapy is programmed, started, and supervised clinically.
Later layers may therefore assume a trained operator for configuration, and may
not assume one for bolus requests.

**The statement bounds success.** `UC-001` succeeds when the patient
receives prescribed analgesia *without exceeding dose, lockout, or safety
limits*. Pain relief alone does not establish success.
The primary use case includes safe dose limits, so lockout logic is part of it rather than an extra safety feature.

## Records in the model

The GPCA model records one clinical use case.

```sysml
use case ucDeliverPcaTherapy : OperationalUseCase {
    attribute :>> useCaseKind = UseCaseKind::care;
    @MemoIdentity { :>> providedId = "UC-001"; :>> label = "Deliver patient controlled analgesia"; }
    attribute :>> useCaseStatement = "Deliver prescribed analgesia safely while allowing patient-controlled bolus requests within configured limits.";
    attribute :>> trigger = "A clinician starts prescribed patient-controlled analgesia therapy.";
    attribute :>> successOutcome = "The patient receives prescribed analgesia without exceeding dose, lockout, or safety limits.";
    ref :>> useContext = hospitalWardContext;
    subject :>> supportingSystem = gpcaPump;
    actor nurseInitiator = actorNurse;
    actor patientActor = actorPatient;
    actor prescriberActor = actorPrescriber;
    actor pharmacistActor = actorPharmacist;
}
```

Its participants are references to the context records rather than restatements of it.
Each native `actor` is bound to an actor element, and the actor's name says
which one initiates; `useContext` points at `hospitalWardContext`. Renaming or re-scoping an actor
therefore propagates, and cannot leave a stale copy behind in the use case.

Note also `trigger` and `successOutcome`. A use case with a trigger but no
success outcome cannot be verified, because nothing states what the device was
supposed to achieve. Both are recorded here so that verification and validation has
something to attach to.

## Why one use case and not twelve

GPCA groups programming, reservoir changes, alarm response and log review within the therapy work. Its workflows and scenarios describe those activities in context. The case study uses one therapy use case to examine the relationships between them.

This is a scope choice for the example. Another project may define separate use cases for therapy, servicing or other work. Use a distinct use case when the purpose and success conditions warrant separate analysis; do not derive the choice from the number of UI interactions.

## Links to the next chapter

The workflow-and-scenario chapter takes `UC-001` and asks how the use case is
actually pursued, including the ways it goes wrong. It inherits:

- the use case's statement, as the criterion for a nominal path;
- the success outcome, as the condition an exception path fails to reach;
- `actorNurse` as operator and `actorPatient` as bolus requester, which
  determines who acts at each step;
- `RFM-001`, which the scenario set must cover.

Three links express this consistency:

- `Motivates` connects a need to a use case.
- Native `actor` identifies the user who pursues it.
- `RealizesUseCase` connects the workflow to the use case it serves.

[Next: Workflows and scenarios](operational-world.md)
