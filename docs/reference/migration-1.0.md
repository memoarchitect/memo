# Move a model to MEMO 1.0

This guide covers the changes between 0.30 and 1.0. The [1.0.0 release notes](../release-notes/1.0.0.md) describe each change in full. To start from an earlier version, follow [Move a model to MEMO 0.26](migration-0.26.md) first.

## Before you start

1. Commit the model.
2. Validate it with the version you use now, and save the findings.
3. Install the matching 1.0 packages. For a MEMO Architect project, run `memo-architect upgrade 1.0.0 --dry-run`, read the result, and run it again without `--dry-run`.

If your project uses a version before 0.30.2, change the views as well. `diagramType` is no longer an attribute of a view. Type each view by its diagram family, as the [0.30.2 release notes](../release-notes/0.30.2.md) say.

## Step 1: rename, in this order

The order matters for the first two rows. `DeployedOn` is a valid name before and after, with a different meaning. If you rename `DeploysTo` first, the two relationships become one and cannot be told apart.

| Order | Before | Now |
| --- | --- | --- |
| 1 | `DeployedOn` | `RunsOn` |
| 2 | `DeploysTo` | `DeployedOn` |
| 3 | `BuildsInto` | `PackagedIn` |
| 4 | `goalStatement` | `useCaseStatement` |
| 5 | `HazardRelatedScenario` | `HazardArisesIn` |
| 6 | `fdaCybersecurity2023` | `fdaCybersecurity` |
| 7 | `memo_artifacts_standards_fda_cybersecurity_2023` | `memo_artifacts_standards_fda_cybersecurity` |

Match whole words. Rename the names in queries, in matrix definitions and in documents too, also where they start with a small letter, such as `deployedOn`. In a document, `FDA Cybersecurity Guidance 2023` is now `FDA Cybersecurity Guidance`.

A `DeployedOn` that keeps its old meaning does not pass unnoticed. Validation reports that the relationship expects a `SoftwareDeploymentUnit`.

## Step 2: change these by hand

| Before | Now |
| --- | --- |
| `allocation : HostedBy allocate node to board;` | `connection : ContainsPart connect board to node;` The container comes first |
| `ClinicalProcedureWorkflow` | `ClinicalProcedure`, with a `ClinicalWorkflow` |
| `OperativeScenario` and `OperativeAction` in a clinical workflow | `ClinicalScenario` and `ClinicalStep` |
| `workflow` on a need | `arisesIn` on the need, which can name a workflow, a scenario or a step |
| `vulnerabilityDisposition` on a vulnerability | A `VulnerabilityAssessment` for the vulnerability |
| Text in `assessmentScope` of a security assessment | A `SecurityAssessmentScope` |
| `semantics`, `unit`, `encoding` or `timestampRequired` on an item that is not data | Remove them, or type the item as a `DataItem`, `InterfaceItem` or `LogicalExchangeItem` |
| A `ConformsTo` link to `cfr820_30` or one of its paragraphs | A link to `cfr820_10c`, and one to the ISO 13485 clause in [this table](../release-notes/1.0.0.md#21-cfr-part-820-as-it-is-now) |
| `component` as an inherited part of `System` or `Subsystem` | Still available. It now comes from `LogicalComponent`, so a component can have components too |

If your project declares a definition with the name of a new one, such as `EthernetPort`, `UsbPort`, `Scenario` or `HardwareSystem`, rename yours or use MEMO's.

## Step 3: review the findings

Validate the model again and compare the findings with the ones you saved.

These rules now report an error for something they accepted before:

| Rule | What to do |
| --- | --- |
| `CR-MED-040` | Give each threat a mitigation, as well as a security requirement |
| `CR-ONT-068` | A state or a behavior tree does not perform a function. Write `entry`, `do` or `exit` in the state, or use `InvokesFunction` |
| `CR-ONT-097` | A clinical step does not perform a functional flow. An operational step does |
| `CR-ONT-139` | Use clinical scenarios and steps in a clinical workflow, and operative ones in an operational workflow |
| `CR-ONT-140` | Let an operational workflow refine a clinical step, not a clinical workflow, scenario or use case |
| `CR-ONT-142`, `CR-ONT-143` | Check the source of `InvokesFunction`, and the number of children of a behavior tree node |

These report a warning:

| Rule | What to do |
| --- | --- |
| `CR-MED-006` | Link a hazardous situation to its harm with `LeadsToHarm`. A general `TracesRisk` link no longer counts |
| `CR-ONT-138` | State the trigger, the conditions and the expected result on the workflow, not on its nominal scenario |
| `CR-ONT-141` | Put the steps of a functional flow in a `FunctionalScenario` |
| `CR-ONT-147`, `CR-ONT-148`, `CR-ONT-150` | Name the part a block diagram or a nested system view belongs to in `subjectElement` |
| `CR-ONT-149` | Declare a part once |
| `CR-MED-042`, `CR-MED-043`, `CR-MED-117` | Assess each vulnerability with a reason, and trace each `APICall` |
| `CR-ONT-144` to `CR-ONT-146` | Check the speed and the signaling of a link against its ports |

`CR-ONT-094` is less strict. A clinical step can state its typical time and difficulty, but not a success probability.

## Step 4: check documents and coverage

- Coverage reports list more open clauses: ISO 13485 for an FDA device, the EU MDR, 21 CFR Part 801, and new clauses of IEC 60601-1 and the FDA cybersecurity guidance. Your existing links still count.
- The built-in document templates keep their ids, and most are rewritten. Compare a generated document with your last approved revision before you replace it.

## Step 5: finish

1. Open the diagrams you use in reviews, and check them against the model.
2. Commit the model with its lock files.

[What stays the same in 1.x](stability.md) says what later releases can change.
