# Model ROS 2 software

A ROS 2 design has two sides, and MEMO keeps them apart:

- **What the software does to the data.** The data, the functions that take and give it, and the
  order the functions run in. None of it names a topic.
- **How the data travels.** Nodes, the topics between them, and the message on each topic. A
  `DataMapping` says which field of a message holds which part of the data.

Allocation connects the two descriptions. Each function is allocated to the node that runs it. Where data
passes between functions on different nodes, a topic between those nodes must carry it. Validation
checks this.

The delivery robot uses the same state estimate for three purposes. Its recorder keeps the complete estimate. Its navigator needs only the smoothed pose. Its supervisor needs only the battery level. This example shows how the same data can travel as a whole or in parts.

[Download the delivery robot model](../assets/modeling/delivery-robot.sysml). The excerpts below come from this file.

The example imports `memo_middleware_ros::*` privately. This makes the ROS 2 definitions available inside the package.
[ROS 2](../ontology/middleware/ros.md) lists its definitions. The
[functional layer](../ontology/functional.md#model-the-data-what-functions-do-to-it-and-how-it-moves)
explains the data-flow rules used here.

## Start with one node

A ROS node has a name and a namespace. In this design, the localizer runs in its own software process. Both types describe one part.

[![The localizer is one part with two types, RosNode and SoftwareProcess.](../assets/modeling/ros-process.svg){ .memo-presentation-graphic }](../assets/modeling/ros-process.svg)

```sysml
part localizer : RosNode, SoftwareProcess {
    attribute :>> nodeNamespace = "/robot/localization";
}
```

### Add two worker threads

[![localizer owns two software threads, estimationThread and smoothingThread.](../assets/modeling/ros-threads.svg){ .memo-presentation-graphic }](../assets/modeling/ros-threads.svg)

Add these declarations inside `localizer`. They describe the intended division of work. The functional allocations below identify the responsible node. The model leaves the scheduling policy open.

```sysml
--8<-- "docs/assets/modeling/delivery-robot.sysml:workers"
```

## 1. The data

The localizer makes one estimate at a time. Each estimate contains a pose, a battery level and the time of measurement. The pose has three values, so the complete state contains five values.

[![RobotState contains pose, battery and a timestamp. SmoothedPose specializes Pose. VelocityCommand is a separate output.](../assets/modeling/ros-state.svg){ .memo-presentation-graphic }](../assets/modeling/ros-state.svg)

```sysml
--8<-- "docs/assets/modeling/delivery-robot.sysml:data"
```

`RobotState` is the whole that the localizer produces. Its parts, `pose` and `battery`, are items
too, so a function can take just one part. `SmoothedPose` is a *form* of `Pose`: the same data at a
later stage. A function that smooths the pose gives a `SmoothedPose`, not a new kind of state.

## 2. The functions: what each takes and gives

The recorder needs the complete state. The battery check needs only one part. The motion planner needs the pose after smoothing. The input types make these differences explicit.

[![The recorder takes the whole state. The pose passes through smooth before plan can use it. The battery level goes directly from estimate to watch.](../assets/modeling/ros-data-flow.svg){ .memo-presentation-graphic }](../assets/modeling/ros-data-flow.svg)

```sysml
--8<-- "docs/assets/modeling/delivery-robot.sysml:functions"
```

The input type determines which part of the state each function can use.

| Function | Takes | Gives |
|---|---|---|
| `estimate` | | the whole `RobotState` |
| `smooth` | a `Pose` | a `SmoothedPose` |
| `plan` | a `SmoothedPose` | a `VelocityCommand` |
| `watch` | a `BatteryLevel` | |
| `logState` | the complete `RobotState` | |

**MEMO infers the data flow from the input and output types.** An output feeds an input
when the output, or one of its parts at any depth, has the input's type or a form of it:

- `estimate` supplies the complete state to `logState`.
- `estimate` feeds `smooth` through the state's `pose` part.
- `smooth` feeds `plan`, because `plan` takes the smoothed form.
- `estimate` feeds `watch` through the state's `battery` part.

`estimate` does not feed `plan` directly: a raw `Pose` is not a `SmoothedPose`. Write a
`FunctionalTransfer` only when two outputs could feed one input. Validation reports the ambiguity
when that happens.

## 3. Functional flows: the order, for a purpose

The battery check can run as soon as the estimate is ready. Motion planning must wait for smoothing. Each flow describes the order required for one of these tasks.

[![The three flows start with estimate. They then plan motion, check the battery or record the state.](../assets/modeling/ros-order.svg){ .memo-presentation-graphic }](../assets/modeling/ros-order.svg)

```sysml
--8<-- "docs/assets/modeling/delivery-robot.sysml:flows"
```

The three flows reuse `driveRobot.estimate`. They specify no order between `watch`, `logState` and `plan`. Validation reports a step that runs before the step that supplies its input.

## 4. The messages, and the data each one carries

A topic identifies a stream of messages. The message type defines the fields in each message. A `DataMapping` binds those fields to the data that the functions use.

### One topic carries the complete item

The recorder needs the pose **before smoothing**, the battery level and the time of measurement. The localizer publishes all five values in one `StateMsg`. The recorder can therefore associate each battery reading with the pose from the same estimate.

[![All five RobotState values map into one StateMsg on topicState, including measuredNs as stampNs.](../assets/modeling/ros-snapshot.svg){ .memo-presentation-graphic }](../assets/modeling/ros-snapshot.svg)

```sysml
--8<-- "docs/assets/modeling/delivery-robot.sysml:full"
```

### Two topics carry selected parts

The navigator needs a processed value. The localizer first calls `smooth` on the pose. It sends the resulting `SmoothedPose` on `topicPose`. The supervisor receives the original `BatteryLevel` on `topicBattery`.

[![The pose mapping binds x to px, y to py and heading to theta. The battery mapping binds chargePercent to percentage.](../assets/modeling/ros-fields.svg){ .memo-presentation-graphic }](../assets/modeling/ros-fields.svg)

```sysml
--8<-- "docs/assets/modeling/delivery-robot.sysml:split"
```

The example uses a custom battery message. Its `percentage` field uses the same units as `chargePercent`. A binding states equality and does not convert units.

Neither of these two messages carries `measuredNs`. A subscriber cannot reconstruct the original state from them. The timestamp is missing and the pose has changed. If a consumer needs the complete estimate, it can subscribe to `topicState`.

## 5. The nodes and the topics between them

Follow the pose from left to right. The two ports refer to the same topic item, `topicPose`. The interface `poseTopic` connects those ports. The topic item and the interface have different roles even though their names are similar.

[![The localizer publishes StateMsg to the recorder, PoseMsg to the navigator and BatteryMsg to the supervisor through separate ports and topic interfaces.](../assets/modeling/ros-topics.svg){ .memo-presentation-graphic }](../assets/modeling/ros-topics.svg)

```sysml
--8<-- "docs/assets/modeling/delivery-robot.sysml:nodes"
```

A node is a `RosNode` and also a `SoftwareProcess` or a `SoftwareThread`. Which one is a design
decision: a node composed with others into one process is a thread, and a node that must survive
another node's fault is its own process. Publisher and subscriber ports name the topic they use.
A `RosTopicInterface` connects a publisher to a subscriber. Services and actions follow the same
pattern with `RosServiceInterface` and `RosActionInterface`.

## 6. Which node runs which function

Read each enclosing box as a node. The actions inside it run on that node. A line that crosses the boundary identifies a transfer between nodes.

[![The localizer runs estimate and smooth. The state, smoothed pose and battery level cross different node boundaries.](../assets/modeling/ros-allocation.svg){ .memo-presentation-graphic }](../assets/modeling/ros-allocation.svg)

```sysml
--8<-- "docs/assets/modeling/delivery-robot.sysml:allocation"
```

The allocations determine where a data flow must cross a node boundary.

- `estimate` → `logState` crosses to the recorder. `stateTopic` carries the complete estimate.
- `estimate` → `smooth` is inside the localizer, so no topic is needed.
- `smooth` → `plan` crosses from the localizer to the navigator. `poseTopic` carries it, and
  `PoseInPoseMsg` says how the smoothed pose sits in the message.
- `estimate` → `watch` crosses to the supervisor. `batteryTopic` carries it.

If a link between two nodes had no topic, validation would report a data flow that nothing carries.
If you move a function to another node, the topics it needs change, and validation shows which.

## 7. Trace a reading through the system

Suppose the localizer estimates a heading of 1.20 radians and a battery charge of 64%. The smoothing function returns a heading of 1.18 radians. These are illustrative values.

[![The recorder retains the original heading, charge and timestamp. The navigator receives the smoothed heading. The supervisor receives the original charge.](../assets/modeling/ros-trace.svg){ .memo-presentation-graphic }](../assets/modeling/ros-trace.svg)

| Value at the source | Publisher → topic item → subscriber | Input at the destination |
| --- | --- | --- |
| `estimate.robotState.pose.heading` | `statePub` → `topicState.theta` → `stateSub` | `logState.reading.pose.heading` |
| `estimate.robotState.measuredNs` | `statePub` → `topicState.stampNs` → `stateSub` | `logState.reading.measuredNs` |
| `smooth.smoothed.heading` | `posePub` → `topicPose.theta` → `poseSub` | `plan.pose.heading` |
| `estimate.robotState.battery.chargePercent` | `batteryPub` → `topicBattery.percentage` → `batterySub` | `watch.battery.chargePercent` |

The recorder and navigator both read a field named `theta`. The message type tells you which heading it represents. Follow the binding in `StateInStateMsg` to find the original heading. Follow `PoseInPoseMsg` to find the smoothed heading.

<a id="deploy-it"></a>

The navigator also receives instructions. Follow the [station lookup service](../ontology/middleware/ros.md#service) and the [navigation action](../ontology/middleware/ros.md#action) to see how the dispatcher requests a trip and tracks its progress.

## 8. Put the localizer and navigator in separate containers

The localizer and navigator exchange a pose on `topicPose`. Each process now runs in its own container. The two topic ports and the message mapping stay the same.

[![The localizer publishes the pose from sensingContainer. The navigator subscribes in navigationContainer.](../assets/modeling/ros-containers.svg){ .memo-presentation-graphic }](../assets/modeling/ros-containers.svg)

```sysml
--8<-- "docs/assets/modeling/delivery-robot.sysml:images"
```

`PackagedIn` identifies the software in each image. The container references that image. `RunsOn` puts each process in its running container.

## 9. Trace the nodes to the processor

The containers share a ROS container runtime. The recorder and supervisor run directly on Linux. All four ROS nodes use one hardware processor.

[![Two containers run on robotRuntime. The recorder and supervisor run directly on Linux. All four nodes share robotCpu.](../assets/modeling/ros-platform.svg){ .memo-presentation-graphic }](../assets/modeling/ros-platform.svg)

```sysml
--8<-- "docs/assets/modeling/delivery-robot.sysml:platform"
```

The physical board contains `robotCpu`. A ROS node represents software, while a `ProcessingNode` represents an execution resource. Sharing a processor does not remove the topic connections between the processes.

The model records the intended deployment. The running installation also needs compatible middleware settings and network access between the processes.

[Model software](software.md) explains the execution links in detail. The [ROS mobile robot example](https://github.com/memoarchitect/memo/tree/main/examples/ros-mobile-robot) adds quality-of-service profiles, a service and an action.
