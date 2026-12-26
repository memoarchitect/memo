<div class="memo-hero" markdown>

<p class="memo-kicker">Medical Engineering Modeling Ontology</p>

# MEMO

**The open System-as-Code engineering ontology for regulated medical devices.**

A typed, architecture-centric SysML v2 library covering clinical use, functions,
subsystems, software, hardware, requirements, ISO 14971 risk, IEC 62304 SOUP,
cybersecurity, and verification evidence.

**Documentation version: 1.0.1 (development)** · [Version notes](release-notes/1.0.1.md)

**Published npm release: 1.0.0** · [Install this release](how-to/install/npm.md) · [npm package](https://www.npmjs.com/package/@memoarchitect/ontology/v/1.0.0)

</div>

## Why You Need a Medical-Device Ontology

General-purpose modeling languages and ALM tools give you generic boxes and generic *"traces to"* links — just like a blank spreadsheet gives you rows and columns. Without a shared **ontology**, every team invents its own conventions:

- One group models a *hazard*, another a *failure mode*, another a *risk* — and nobody can roll up safety coverage across subsystems.
- Generic trace links say two items are related, but never **how** — does a test verify a requirement, exercise a function, or prove a risk control?
- Automated checks become impossible, so teams fall back on weeks of manual DHF and traceability reconciliation before every 510(k), PMA, or EU MDR audit.

**MEMO gives every discipline one typed, computable vocabulary:**

- **One language across silos:** Clinical, Human Factors, Systems, Software, Hardware, Cybersecurity, and RA/QA share exact, unambiguous definitions (`ClinicalProcedure`, `SystemFunction`, `SOUPComponent`, `Hazard`, `RiskControlMeasure`, `TestWorkflow`, `ReleaseRecord`).
- **Typed semantics for real impact analysis:** Explicit relationships (`ExercisesFunction`, `Mitigates`, `SatisfiedBy`, `PackagedIn`, `RunsOn`) let tools compute blast radius from the architecture instead of guessing from flat text.
- **Automated regulatory closure:** Because ISO 14971, IEC 62304, IEC 62366, and FDA cybersecurity concepts are built into the types themselves, your CI pipeline can check completeness continuously — **like a compiler for your assurance stack**.
- **Open & federated:** Plain SysML v2 text files in Git that federate PLM BOMs, CycloneDX SBOMs, ALM spreadsheets, and bench telemetry with zero vendor lock-in.

[![Architecture-centric medical device development V-model centered on the MEMO model](assets/architecture-centric-development.svg){ .memo-presentation-graphic }](assets/architecture-centric-development.svg)

!!! note "Coming from 0.30 or earlier?"
    Some names changed in 1.0, including the deployment relationships.
    [Move a model to MEMO 1.0](reference/migration-1.0.md) gives the steps.

## Start here

<div class="memo-card-grid" markdown>

<div class="memo-card memo-card-purple" markdown>

### [Why MEMO](why/index.md)

The engineering problem: keeping design intent, risk controls and evidence
applicable as a device changes.

</div>

<div class="memo-card memo-card-blue" markdown>

### [What is MEMO](what/index.md)

The concepts: how the ontology, relationships, viewpoints and methodology work
together.

</div>

<div class="memo-card memo-card-teal" markdown>

### [The ontology](ontology/index.md)

Definitions, relationships and usage examples, organized by layer and discipline.

</div>

<div class="memo-card memo-card-orange" markdown>

### [Getting Started](getting-started.md)

Install MEMO and build your first model.

</div>

</div>

!!! note "Stable from 1.0"
    A model that works with 1.0 works with every later 1.x release. [What stays the same in 1.x](reference/stability.md) says what is covered and which parts are still a draft.
    Use an exact npm version or a [tagged release](https://github.com/memoarchitect/memo/tags) for reproducible project work.

## Project links

- [MEMO Ontology GitHub repository](https://github.com/memoarchitect/memo)
- [MEMO Tools (`packages/tools`)](https://github.com/memoarchitect/memo/tree/main/packages/tools) · [CLI Reference](https://memoarchitect.com/memo-architect/cli/commands/)
- [MEMO Architect documentation](https://memoarchitect.com/memo-architect/) · [GitHub repository](https://github.com/memoarchitect/memo-architect)
- [MEMO product website](https://memoarchitect.com/)
- [External references](reference/external-references.md): the languages, methods, standards and projects MEMO draws on

---

`memo::` · open source · SysML v2 · ISO 14971 · IEC 62304 · ISO/IEC/IEEE 42010
