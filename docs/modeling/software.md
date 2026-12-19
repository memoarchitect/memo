# Model software

Software is modelled in three trees, and each answers one question:

| Tree | Answers | Written as |
|---|---|---|
| Systems | What the product is, what it is made of, and what it works with. | `SystemOfSystems`, `System` and `Subsystem` parts, nested. |
| Software | Which processes and threads make up the software, and how they talk. | A `SoftwareSystem` holding `SoftwareProcess` parts, which hold `SoftwareThread` parts. Ports and interfaces between them. |
| Platform | Where each process runs. | `ProcessingNode`, `OperatingSystem`, `ContainerRuntime`, `Container`, each deployed on the one below it with `DeployedOn`. |

A process runs inside a container on an operating system, but it is not a *part* of the container.
Running somewhere is deployment, not composition, so the platform stack is a chain of allocations.
That keeps one software tree no matter how it is deployed, and the same process can be deployed
differently in another configuration.

The example is a monitoring system that raises alarms and sends records to the hospital's records
system. The [Implementation layer](../ontology/implementation.md) and the
[Realization layer](../ontology/realization.md) list every definition used here.

## 1. Systems, subsystems and the systems you work with

```sysml
part def ClinicSystems specializes SystemOfSystems;
part def MonitoringSystem specializes System;
part def HospitalRecords specializes System;
part def AlarmSubsystem specializes Subsystem;

part clinic : ClinicSystems {
    part monitoring : MonitoringSystem :> constituentSystem {
        attribute :>> origin = SystemOriginKind::internal;
        part alarms : AlarmSubsystem :> subsystem {
            port alarmFeed : LogicalPort;
        }
        port recordsOut : LogicalPort;
    }
    part records : HospitalRecords :> constituentSystem {
        attribute :>> origin = SystemOriginKind::external;
        port recordsIn : ~LogicalPort;
    }
    interface monitoringToRecords : LogicalInterface connect monitoring.recordsOut to records.recordsIn;
}
```

- **A system of systems** holds systems that are operated and managed on their own. Your system and
  the hospital's records system are both constituents of it.
- **An external system** is a `System` with `origin = SystemOriginKind::external`. It is built by
  others: you model its boundary and the interface to it, and you rely on what its maker states. It
  is not decomposed.
- **A subsystem** is nested in its system, and a subsystem can hold subsystems.

## 2. Processes, threads and inter-process communication

```sysml
item def AlarmEvent specializes DataItem;
item def VitalSample specializes DataItem;

part monitoringSoftware : SoftwareSystem {
    part acquisition : SoftwareProcess {
        attribute :>> addressSpaceIsolated = true;
        part samplerThread : SoftwareThread;
        out port samples : SoftwareDataPort { out item sample : VitalSample; }
    }
    part alarmManager : SoftwareProcess {
        attribute :>> addressSpaceIsolated = true;
        part evaluatorThread : SoftwareThread;
        part notifierThread : SoftwareThread;
        in port samples : SoftwareDataPort { in item sample : VitalSample; }
        out port alarmsOut : SoftwareEventDataPort { out item alarm : AlarmEvent; }
    }
    part display : SoftwareProcess {
        in port alarmsIn : SoftwareEventDataPort { in item alarm : AlarmEvent; }
    }

    interface sampleChannel : ComponentExchange connect acquisition.samples to alarmManager.samples {
        attribute :>> timingSemantics = "shared memory, latest value";
    }
    flow sampleFlow of VitalSample from acquisition.samples.sample to alarmManager.samples.sample;
    interface alarmQueue : ComponentExchange connect alarmManager.alarmsOut to display.alarmsIn {
        attribute :>> timingSemantics = "POSIX message queue, depth 16";
    }
    flow alarmFlow of AlarmEvent from alarmManager.alarmsOut.alarm to display.alarmsIn.alarm;
}
allocation : RealizedBy allocate clinic.monitoring to monitoringSoftware;
allocation : RealizedBy allocate clinic.monitoring.alarms to monitoringSoftware.alarmManager;
```

- **A process is a protected address space.** `addressSpaceIsolated` is what a safety argument cites
  when it says a fault in one process cannot corrupt another. Threads are parts of their process.
- **The port type says how delivery behaves.** `SoftwareDataPort` keeps the latest value and never
  queues. `SoftwareEventPort` queues events. `SoftwareEventDataPort` queues events that carry data.
- **IPC is an interface and a flow.** `ComponentExchange` is the channel between two processes'
  ports. Its `timingSemantics` names the mechanism: shared memory, a message queue, a socket, a pipe.
  The flow says which item crosses it.
- **Software realizes the systems.** `RealizedBy` links a system or subsystem to the software that
  realizes it.

For middleware topics, use the opt-in [Messaging](../ontology/middleware/messaging.md) package, or the
[ROS 2](../ontology/middleware/ros.md) package. [Model ROS 2 software](ros.md) shows a worked
example.

## 3. Where it runs: node, operating system, container runtime, container

```sysml
part monitorNode : ProcessingNode {
    attribute :>> nodeKind = ProcessingNodeKind::CPU;
}
part hostOs : OperatingSystem {
    attribute :>> osFamily = "Linux";
    part :>> kernel : OperatingSystemKernel;
}
part containerEngine : ContainerRuntime {
    attribute :>> runtimeEngine = "containerd";
}
part alarmImage : ContainerImage {
    attribute :>> imageReference = "registry.example.com/alarms:1.0.0";
}
part alarmContainer : Container {
    ref :>> image = alarmImage;
}
allocation : BuildsInto allocate monitoringSoftware.acquisition to alarmImage;
allocation : BuildsInto allocate monitoringSoftware.alarmManager to alarmImage;
allocation : DeploysTo allocate alarmImage to monitorNode;

allocation : DeployedOn allocate hostOs to monitorNode;
allocation : DeployedOn allocate containerEngine to hostOs;
allocation : DeployedOn allocate alarmContainer to containerEngine;
allocation : DeployedOn allocate monitoringSoftware.acquisition to alarmContainer;
allocation : DeployedOn allocate monitoringSoftware.alarmManager to alarmContainer;
allocation : DeployedOn allocate monitoringSoftware.display to hostOs;
```

Read the `DeployedOn` lines from the bottom up. The display runs directly on the host operating
system. The other two processes run in a container, the container runs on the container runtime,
the runtime runs on the host operating system, and that runs on the node. A hypervisor or an RTOS
partition is another layer of the same chain. The image is separate from the container: software
`BuildsInto` an image, the image `DeploysTo` a node, and a container runs the image.

## What validation asks next

Validation then asks each process and thread to name what it realizes: a module (`Realizes`), or a
logical component (`RealizedBy`). It also asks that the processing node be part of a physical element.
[Model hardware](hardware.md) shows that tree.
