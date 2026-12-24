# Model software

A monitor samples a signal, checks each reading and displays an alarm when a reading needs attention. This example starts with the process that decides whether to raise an alarm. It then adds the processes that supply readings and display alarms.

[Download the monitor model](../assets/modeling/monitor-software.sysml). The [views and evidence guide](views-evidence.md) uses the same model to check how long an alarm takes to reach the display.

<a id="2-processes-threads-and-inter-process-communication"></a>

[Go to the AADL example](#aadl) to model a display with its own processor.

## 1. Start with one process

A `SoftwareProcess` represents a running program with its own address space. The monitor software owns the process named `alarmManager`. At this stage we only need to know where the process belongs.

[![The software system contains one process called alarmManager.](../assets/modeling/software-process.svg){ .memo-presentation-graphic }](../assets/modeling/software-process.svg)

```sysml
part monitoringSoftware : SoftwareSystem {
    part alarmManager : SoftwareProcess;
}
```

The next steps expand these declarations. The downloadable model contains the assembled version.

## 2. Add threads inside the process

A thread is a unit of work that the operating system schedules. The alarm manager has two threads. One checks readings. The other reports alarms. Both share the process address space.

[![alarmManager owns two software threads, evaluatorThread and notifierThread.](../assets/modeling/software-threads.svg){ .memo-presentation-graphic }](../assets/modeling/software-threads.svg)

Replace the semicolon after `SoftwareProcess` with a body.

```sysml
part alarmManager : SoftwareProcess {
    --8<-- "docs/assets/modeling/monitor-software.sysml:threads"
}
```

`addressSpaceIsolated` records the intended isolation between processes. The two threads can still share memory. Their order of declaration does not specify which thread runs first.

## 3. Define the input and output

A reading and an alarm have different delivery needs. The evaluator needs the latest reading. The display needs to receive individual alarm events, including events that arrive while it handles an earlier one.

[![A VitalSample enters the samples port. An AlarmEvent can leave through alarmsOut.](../assets/modeling/software-ports.svg){ .memo-presentation-graphic }](../assets/modeling/software-ports.svg)

Define the items at package level.

```sysml
--8<-- "docs/assets/modeling/monitor-software.sysml:items"
```

Add the ports inside `alarmManager`, alongside its threads.

```sysml
--8<-- "docs/assets/modeling/monitor-software.sysml:manager-ports"
```

The port identifies the boundary. The item inside it identifies what crosses that boundary. For example, `alarmManager.samples.sample` identifies the reading at the input port.

## 4. Send readings between processes

The `acquisition` process owns the sampling thread. It writes each new reading to a shared location. If it writes three times before the alarm manager reads, only the third value remains available.

[![Successive writes replace samples A and B with C in one shared slot.](../assets/modeling/software-latest.svg){ .memo-presentation-graphic }](../assets/modeling/software-latest.svg)

Add `acquisition` inside `monitoringSoftware`, alongside `alarmManager`.

```sysml
--8<-- "docs/assets/modeling/monitor-software.sysml:acquisition"
```

Connect the ports in their common owner, `monitoringSoftware`. The interface describes the channel. The flow identifies the item and its direction.

```sysml
--8<-- "docs/assets/modeling/monitor-software.sysml:sample"
```

## 5. Queue alarms for the display

An alarm must wait if the display is busy. A `SoftwareEventDataPort` queues events with their data. Use a `SoftwareEventPort` when the event needs no payload.

[![Three equal-priority alarms occupy three queue slots. The display receives the oldest event first.](../assets/modeling/software-queue.svg){ .memo-presentation-graphic }](../assets/modeling/software-queue.svg)

Add the receiving process and the queue inside `monitoringSoftware`.

```sysml
--8<-- "docs/assets/modeling/monitor-software.sysml:display"
--8<-- "docs/assets/modeling/monitor-software.sysml:alarm"
```

The queue holds up to 16 events in this design. The model leaves the response to a full queue unspecified. The `timingSemantics` field describes the intended mechanism. It does not configure the operating system.

## 6. Follow a reading across all three processes

[![Acquisition shares the latest VitalSample with the alarm manager. A separate queue delivers AlarmEvent messages to the display.](../assets/modeling/software-processes.svg){ .memo-presentation-graphic }](../assets/modeling/software-processes.svg)

Follow `sampleFlow` from the sampler to the alarm manager. If the evaluation calls for an alarm, the notifier sends a new `AlarmEvent` through `alarmFlow`. The two flows carry different items. The process ports identify where they cross each boundary.

For a publish and subscribe design, see [Messaging](../ontology/middleware/messaging.md) and [Model ROS 2 software](ros.md).

<a id="1-systems-subsystems-and-the-systems-you-work-with"></a>

## 7. Relate the processes to the system

The monitor belongs to a clinic that also uses an independently managed records system. Both systems belong to `clinic`. The monitor owns the alarm subsystem. Only the boundary of the external records system appears here.

[![The monitoring system owns the alarm subsystem. Its recordsOut port connects to recordsIn on the external records system.](../assets/modeling/software-boundary.svg){ .memo-presentation-graphic }](../assets/modeling/software-boundary.svg)

The [Implementation layer](../ontology/implementation.md) and the
[Realization layer](../ontology/realization.md) list every definition used here.

```sysml
--8<-- "docs/assets/modeling/monitor-software.sysml:system"
```

The two `RealizedBy` allocations connect the design to the software. The monitor uses the entire software system. Its alarm subsystem uses the alarm manager process.

<a id="3-where-it-runs-node-operating-system-container-runtime-container"></a>

## 8. Build a container image

An image is the versioned software package that you install. This image contains the acquisition and alarm manager software. The display runs separately.

[![The alarm image includes acquisition and alarmManager. Display has no BuildsInto link to this image.](../assets/modeling/software-image.svg){ .memo-presentation-graphic }](../assets/modeling/software-image.svg)

```sysml
--8<-- "docs/assets/modeling/monitor-software.sysml:image"
```

## 9. Run the image in a container

A container is a running instance of an image. The container references its image. The `DeployedOn` allocations identify the execution host for each process and for the container.

[![Both processes run in alarmContainer. The container references alarmImage and runs on containerEngine.](../assets/modeling/software-container.svg){ .memo-presentation-graphic }](../assets/modeling/software-container.svg)

```sysml
--8<-- "docs/assets/modeling/monitor-software.sysml:container"
```

## 10. Place the software on the hardware

The monitor board contains a processor. The processor runs Linux. The `DeploysTo` link records where the image is installed. The `DeployedOn` links describe where the software runs.

[![The board contains monitorNode. The image deploys to that node, which also runs the operating system.](../assets/modeling/software-board.svg){ .memo-presentation-graphic }](../assets/modeling/software-board.svg)

```sysml
--8<-- "docs/assets/modeling/monitor-software.sysml:hardware"
```

### Read the complete deployment

[![Acquisition and alarmManager run in a container on containerd. Display runs directly on Linux. Both paths reach monitorNode.](../assets/modeling/software-platform.svg){ .memo-presentation-graphic }](../assets/modeling/software-platform.svg)

The display runs directly on Linux. The other two processes share a container on the same processor. Changing a process placement changes its deployment link. Its threads and ports still belong to that process.

## AADL example — a remote display { #aadl }

Suppose the display moves to a separate panel. The alarm manager now sends a notification across a bus. How often does the manager check the reading? How much time can the bus use before the notification arrives too late?

This variant uses the Architecture Analysis and Design Language (AADL) concepts that MEMO supports in SysML v2. The [remote display model](../assets/modeling/remote-display.sysml) is a separate download. Its timing values are design assumptions.

### Schedule the evaluation thread

The operating system releases the evaluator every 20 ms. Each time, the thread calls `limits.checkLimit` and must finish within 12 ms of release. The diagram assumes that execution starts immediately and takes 4 ms.

[![With immediate execution, the thread runs from 0 to 4 ms and from 20 to 24 ms. Its deadlines are 12 and 32 ms.](../assets/modeling/aadl-dispatch.svg){ .memo-presentation-graphic }](../assets/modeling/aadl-dispatch.svg)

```sysml
--8<-- "docs/assets/modeling/remote-display.sysml:dispatch"
```

If the first execution starts at 9 ms, it finishes at 13 ms. It misses the deadline by 1 ms, even though it finishes before the next release. The period alone cannot tell you whether the thread finishes on time.

### Send an event in each direction

The panel only needs to know that an alarm is pending. A `SoftwareEventPort` carries that signal without a payload. The panel sends a separate event when the operator acknowledges the alarm.

[![The manager notifies the panel. The panel sends a separate acknowledgment back to the manager.](../assets/modeling/aadl-events.svg){ .memo-presentation-graphic }](../assets/modeling/aadl-events.svg)

```sysml
--8<-- "docs/assets/modeling/remote-display.sysml:events"
```

Use a `SoftwareEventDataPort` instead if the panel needs the alarm description. The [alarm queue](#5-queue-alarms-for-the-display) shows that alternative.

### Assign processors, memory and the bus

The manager runs on `controlCpu` and uses `localRam`. The panel runs on `panelCpu`. Both exchanges use the same bus. The model assigns 3 ms of bus latency to the notification. The return trip has its own binding.

[![The manager uses local RAM on the control side. Both exchanges use panelBus. The panel runs on a second processor.](../assets/modeling/aadl-bindings.svg){ .memo-presentation-graphic }](../assets/modeling/aadl-bindings.svg)

```sysml
--8<-- "docs/assets/modeling/remote-display.sysml:bindings"
```

### Identify the start and end of the path

The delivery interval starts when the alarm logic sends the notification. It ends when the indication component receives it. A `FlowSpecification` identifies each boundary. The two `RealizedBy` allocations connect these logical components to their processes.

[![The path starts at alarmLogic.raised and ends at indication.received.](../assets/modeling/aadl-segments.svg){ .memo-presentation-graphic }](../assets/modeling/aadl-segments.svg)

```sysml
--8<-- "docs/assets/modeling/remote-display.sysml:segments"
```

### Set a budget for the complete path

Allow 10 ms for delivery. If the bus takes 3 ms, the two processes have 7 ms in total for the remaining work, including queuing and scheduling delays. The wait for the next evaluation and the operator’s response both fall outside this interval.

[![The 10 ms notification budget leaves 7 ms for all delays other than the assumed 3 ms bus latency.](../assets/modeling/aadl-budget.svg){ .memo-presentation-graphic }](../assets/modeling/aadl-budget.svg)

```sysml
--8<-- "docs/assets/modeling/remote-display.sysml:budget"
```

`segmentOrder` puts the source first and the sink second. To check the budget, compare the send and receive timestamps for the same notification. The [test run example](views-evidence.md) shows how to record measured delays for the original monitor.

## What validation asks next

The example describes the communication and deployment paths. A complete design also identifies the module or logical component that each process and thread implements. Use `Realizes` for a module and `RealizedBy` from a logical component. See [Model hardware](hardware.md) for the physical structure.

[Review the alarm queue and its test results](views-evidence.md).
