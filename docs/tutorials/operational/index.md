# Model the use, step by step

The hardware series modeled what the pulse oximeter **is**. This series models
the work it is used in: who uses it, for what use case, in which setting, and the
steps of that work. It follows IEC 62366-1, which builds usability engineering
on exactly these things, and it keeps MEMO's two levels apart:

- **Level 1, Clinical Procedures:** the work as the care team does it, with no product
  named. It is the baseline any device is judged against.
- **Level 2, system:** the same work done with one product, where times and
  probabilities belong, and where steps reach the functions the device performs.

Each lesson follows the hardware series' structure.
It introduces an idea, shows the added lines, explains their notation, meaning and purpose, and gives the file so far.

## Before you start

This series continues [Model hardware, step by step](../hardware/index.md).
It uses that series' clinician, need and system definition.
Lesson 7 adds to the hardware file. Have the finished `pulse_oximeter.sysml` in your project's
`model/systems/product/arch/logical/` folder.

The new work goes in a second file, `pulse_oximeter_use.sysml`, in
`model/sos/arch/operational/`, as its own package. Lesson 1 shows how to tell the project about it.

## Lessons

| # | Lesson | You add |
|---|---|---|
| 1 | [The setting](01-the-setting.md) | `OperationalEntity`, `UseContext`, a second file |
| 2 | [The use case](02-the-use-case.md) | `ClinicalUseCase`, `subject`, `actor`, `Motivates` |
| 3 | [The steps](03-the-steps.md) | `action def … specializes ClinicalStep` |
| 4 | [The workflow](04-the-workflow.md) | `ClinicalWorkflow`, `RealizesUseCase` |
| 5 | [The nominal scenario](05-the-nominal-scenario.md) | `ClinicalScenario`, step usages, `first … then` |
| 6 | [An alternate scenario](06-an-alternate-scenario.md) | `scenarioKind = alternate`, reused steps |
| 7 | [Who does each step](07-who-does-each-step.md) | `perform action … references …`, in the hardware file |
| 8 | [Level 2: with the oximeter](08-level-two.md) | `OperationalUseCase`, `OperationalWorkflow`, `#refinement`, numbers, `perform` of a function |
| 9 | [Recap](09-recap.md) | — |
