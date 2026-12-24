# Views and evidence

A view selects model elements and presents them as a diagram, table or document. The [monitor software](software.md) has three processes. A software designer needs to see how they communicate. A reviewer needs to know whether the alarm reaches the display in time.

Both reviews use [the same SysML model](../assets/modeling/monitor-software.sysml). The figures below illustrate what each view selects.

<a id="a-view-is-not-a-second-model"></a>
<a id="depth-is-a-view-decision-not-a-model-decision"></a>

## 1. Show the process structure

The alarm manager owns two threads. A reviewer can start with the process and expand it to inspect its threads. The model keeps the same ownership in both presentations.

[![Expanding alarmManager reveals its two existing threads. Both views refer to the same process.](../assets/modeling/view-depth.svg){ .memo-presentation-graphic }](../assets/modeling/view-depth.svg)

```sysml
--8<-- "docs/assets/modeling/monitor-software.sysml:structure"
```

`expose` identifies the existing software system. The view’s `depth` sets the initial level of detail. Folding or expanding a process changes what the reader sees.

## 2. Follow the alarm to the display

A structure view shows which threads belong to a process. To find where the alarm crosses a process boundary, use an internal block view of the same system.

[![Acquisition shares the latest VitalSample with the alarm manager. A separate queue delivers AlarmEvent messages to the display.](../assets/modeling/software-processes.svg){ .memo-presentation-graphic }](../assets/modeling/software-processes.svg)

```sysml
--8<-- "docs/assets/modeling/monitor-software.sysml:connections"
```

The `sampleChannel` supplies readings to the alarm manager. The `alarmQueue` carries alarms to the display. The reviewer wants to measure the delay on that second connection.

<a id="evidence-closes-the-loop"></a>

## Recording assessment evidence

### 3. Define the interval and the test

In this example, the display must receive an alarm within 100 ms of transmission. Start the timer when the alarm leaves `alarmsOut`. Stop it when the same event arrives at `alarmsIn`.

[![The test starts at alarmsOut and stops at alarmsIn. It excludes processing before sending and screen refresh after receipt.](../assets/modeling/view-interval.svg){ .memo-presentation-graphic }](../assets/modeling/view-interval.svg)

```sysml
--8<-- "docs/assets/modeling/monitor-software.sysml:case"
```

The requirement sets the limit. The case names the requirement as its subject and defines the acceptance criterion. This check excludes the time the display takes to draw the alarm.

### 4. Record one execution

The first run measures 80 ms on release 1.0.0. It passes the 100 ms criterion. The measurements in this guide are illustrative.

[![Release 1.0.0 passes at 80 ms.](../assets/modeling/view-run.svg){ .memo-presentation-graphic }](../assets/modeling/view-run.svg)

```sysml
--8<-- "docs/assets/modeling/monitor-software.sysml:first-run"
```

The run identifies the tested queue, configuration, software version, measurement and verdict. `ProducesEvidence` links the case to the run.

### 5. Repeat the test after an update

Release 1.1.0 uses the same test. The delay increases to 120 ms. Keep the first run and create a second record.

[![Release 1.0.0 passes at 80 ms. Release 1.1.0 fails at 120 ms against the same 100 ms limit.](../assets/modeling/view-comparison.svg){ .memo-presentation-graphic }](../assets/modeling/view-comparison.svg)

```sysml
--8<-- "docs/assets/modeling/monitor-software.sysml:second-run"
```

The second run exceeds the limit by 20 ms. The earlier pass still describes release 1.0.0. Neither run explains why the delay changed.

## 6. Review the evidence together

[![The grid selects the case, the two runs and their ProducesEvidence links. Each result stays on its own run.](../assets/modeling/view-grid.svg){ .memo-presentation-graphic }](../assets/modeling/view-grid.svg)

```sysml
--8<-- "docs/assets/modeling/monitor-software.sysml:review"
```

The grid selects existing records and links. A reviewer can compare the results by release.

| Case | Run | Software version | Delay | Limit | Verdict |
| --- | --- | --- | ---: | ---: | --- |
| `deliveryTest` | `firstRun` | 1.0.0 | 80 ms | 100 ms | Pass |
| `deliveryTest` | `secondRun` | 1.1.0 | 120 ms | 100 ms | Fail |

For an actual review, also record the procedure version, test environment, deviations, evidence location and approval status. If a run is missing, check the source record and the view selection before concluding that nobody ran the test.

## Choose a view for another review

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

<a id="continue-the-story"></a>

## Worked example

The [GPCA case study](../case-studies/gpca/index.md) follows this path through a complete reference model.
It connects clinical scenarios, architecture, risk and evidence in an ISO/IEC/IEEE 42010 architecture description.
