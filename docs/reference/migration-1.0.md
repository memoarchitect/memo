# Move a model to MEMO 1.0

This guide covers the changes between 0.30 and 1.0. The [1.0.0 release notes](../release-notes/1.0.0.md) describe each change in full. To start from an earlier version, follow [Move a model to MEMO 0.26](migration-0.26.md) first.

## Before you start

1. Commit the model.
2. Validate it with the version you use now, and save the findings.
3. Install the matching 1.0 packages. For a MEMO Architect project, run `memo-architect upgrade 1.0.0 --dry-run`, read the result, and run it again without `--dry-run`.

If the project or your user settings name `opensysml` as the compiler, choose `sysml-toolkit` or `syside` first. MEMO no longer runs OpenSysML. See [Choose a compiler](../how-to/install/compilers.md).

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
| `ProjectMethodBinding` with `projectName` | `ModelMethodBinding` with `modelName` |
| `UIState` | A SysML `state` that the UI element exhibits, with `exhibit state` |
| `UIEvent` | A SysML item or signal that triggers the transition |
| `MaxResponseTimeConstraint`, `LockoutIntervalConstraint` | A `TimingConstraint`, or a `require constraint` that compares the two durations |
| `endToEndLatencyBudgetMs` on a functional flow | `latencyBudgetMs` on an `EndToEndFlow` that names its data |
| Text in the attributes of [this table](#text-attributes-that-are-now-quantities-or-references) | A quantity with a unit, or a reference |
| A usage typed directly by `MemoAction`, `MemoPort` or `MemoVerificationCase` | A usage of one of their subtypes. The three are now abstract |
| `scenario` on a `TaskDifficultyAssessment` that names something else | A `Scenario` or one of its subtypes |
| `component` as an inherited part of `System` or `Subsystem` | Still available. It now comes from `LogicalComponent`, so a component can have components too |

If your project declares a definition with the name of a new one, such as `EthernetPort`, `UsbPort`, `Scenario` or `HardwareSystem`, rename yours or use MEMO's.

### Text attributes that are now quantities or references

A quantity has a number and a unit, such as `12 [V]`, `2 [A]` or `24 [h]`. Remove an attribute that you left empty.

| Attribute | Now |
| --- | --- |
| `ratedVoltageV` | A voltage, `ElectricPotentialDifferenceValue` |
| `ratedCurrentA` | A current, `ElectricCurrentValue` |
| `capacity` of a battery | An electric charge, `ElectricChargeValue` |
| `pressureRating` | A pressure, `PressureValue` |
| `contactDuration` | A duration, `DurationValue` |
| `nominalValue` of a `PhysicalFlow` or `PhysicalTransfer` | A quantity: `nominalValue = 50 [milli*A]` replaces `nominalValue = "50"` with `unit = "mA"` |
| `quantity` and `unit` of a `PhysicalFlow` or `PhysicalTransfer` | Removed. Say what moves in the `doc` of the flow |
| `sharedResources` | References to the shared parts |
| `faultContainment` | A reference to a `FaultContainmentRegion` |
| `safetyPartition` | A reference to an `IsolationBoundary` |
| `certificationEvidence` | References to evidence elements |

Change `quantity` and `unit` before you validate. Each one left in a model is an unresolved reference, and the rules do not run until it is gone. Text in `contactDuration` gives a warning from the compiler.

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
| `CR-MED-033` | Link each test run to one verification or validation case with `ProducesEvidence` |
| `CR-MED-034` | State the reason for a sample size |
| `CR-MED-035` | Check a verification case whose recorded runs have no pass |
| `CR-MED-036` | Put a Class B or C module that implements a risk control in an `IsolationBoundary` or a `FaultContainmentRegion` |
| `CR-MED-037` | Trace a Class C module to a cause of a hazard or to a risk control |

`CR-ONT-094` is less strict. A clinical step can state its typical time and difficulty, but not a success probability.

## Step 4: check documents and coverage

- Coverage reports list more open clauses: ISO 13485 for an FDA device, the EU MDR, 21 CFR Part 801, and new clauses of IEC 60601-1 and the FDA cybersecurity guidance. Your existing links still count.
- The built-in document templates keep their ids, and most are rewritten. Compare a generated document with your last approved revision before you replace it.

### Queries in your own document templates

This applies from MEMO Architect 1.0.0. `kind:` in a `memo-query` block reads a kind and every kind that specializes it, the kinds your own model declares included. Before, it read elements of exactly that kind. Tables and counts can get more rows.

1. Generate your documents and compare them with the versions you had.
2. Where a table must leave kinds out, name them in `except:`, such as `except: SOUPSoftwareModule`. The kinds that specialize them are left out too.
3. Remove the kinds you listed only because they specialize another kind in the same list. They do no harm if they stay.

Queries with `where: kind is`, and graph queries, already read specializations.

## Step 5: finish

1. Open the diagrams you use in reviews, and check them against the model.
2. Commit the model with its lock files.

[What stays the same in 1.x](stability.md) says what later releases can change.
