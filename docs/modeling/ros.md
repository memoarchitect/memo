# Model ROS 2 software

A ROS 2 design has two sides, and MEMO keeps them apart:

- **What the software does to the data.** The data, the functions that take and give it, and the
  order the functions run in. None of it names a topic.
- **How the data travels.** Nodes, the topics between them, and the message on each topic. A
  `DataMapping` says which field of a message holds which part of the data.

The two sides meet in allocation. Each function is allocated to the node that runs it. Where data
passes between functions on different nodes, a topic between those nodes must carry it. Validation
checks this.

The example is a delivery robot. A localizer estimates the robot's state and smooths its pose. A
navigator plans motion from the smoothed pose. A supervisor watches the battery. The state is
**split over two topics**: the pose goes to the navigator on one topic, and the battery level goes to
the supervisor on another.

Import the opt-in package first: `public import memo_middleware_ros::*;`.
[ROS 2](../ontology/middleware/ros.md) lists its definitions. The
[functional layer](../ontology/functional.md#model-the-data-what-functions-do-to-it-and-how-it-moves)
explains the data-flow rules used here.

## 1. The data

```sysml
item def Pose { attribute x : Real; attribute y : Real; attribute heading : Real; }
item def SmoothedPose specializes Pose;
item def BatteryLevel { attribute chargePercent : Real; }
item def RobotState specializes DataItem {
    item pose : Pose;
    item battery : BatteryLevel;
    attribute measuredNs : Integer;
}
item def VelocityCommand specializes DataItem { attribute linear : Real; attribute angular : Real; }
```

`RobotState` is the whole that the localizer produces. Its parts, `pose` and `battery`, are items
too, so a function can take just one part. `SmoothedPose` is a *form* of `Pose`: the same data at a
later stage. A function that smooths the pose gives a `SmoothedPose`, not a new kind of state.

## 2. The functions: what each takes and gives

```sysml
action def EstimateState :> ComponentFunction { out item robotState : RobotState; }
action def SmoothPose :> ComponentFunction { in item raw : Pose; out item smoothed : SmoothedPose; }
action def PlanMotion :> ComponentFunction { in item pose : SmoothedPose; out item command : VelocityCommand; }
action def WatchBattery :> ComponentFunction { in item battery : BatteryLevel; }

part def DeliveryRobot specializes System;
part robot : DeliveryRobot;
action driveRobot : SystemFunction {
    action estimate : EstimateState;
    action smooth : SmoothPose;
    action plan : PlanMotion;
    action watch : WatchBattery;
}
#FunctionalRoot dependency from robot to driveRobot;
```

Each function is an operator on the data. It declares exactly the item it uses, and no more:

| Function | Takes | Gives |
|---|---|---|
| `estimate` | | the whole `RobotState` |
| `smooth` | a `Pose` | a `SmoothedPose` |
| `plan` | a `SmoothedPose` | a `VelocityCommand` |
| `watch` | a `BatteryLevel` | |

**The data flow is worked out from these types, so you write no flows.** An output feeds an input
when the output, or one of its parts at any depth, has the input's type or a form of it:

- `estimate` feeds `smooth` through the state's `pose` part.
- `smooth` feeds `plan`, because `plan` takes the smoothed form.
- `estimate` feeds `watch` through the state's `battery` part.

`estimate` does not feed `plan` directly: a raw `Pose` is not a `SmoothedPose`. Write a
`FunctionalTransfer` only when two outputs could feed one input. Validation reports the ambiguity
when that happens.

## 3. Functional flows: the order, for a purpose

```sysml
action followPath : FunctionalFlow {
    action estimate :> driveRobot.estimate;
    action smooth :> driveRobot.smooth;
    action plan :> driveRobot.plan;
    first estimate then smooth;
    first smooth then plan;
}
action watchCharge : FunctionalFlow {
    action estimate :> driveRobot.estimate;
    action watch :> driveRobot.watch;
    first estimate then watch;
}
```

A functional flow reuses the functions and puts them in order. It does not change what they take
or give. Validation reports a step that is ordered before the step that gives it its data.

## 4. The messages, and the data each one carries

```sysml
item def PoseMsg specializes RosMessage {
    attribute :>> rosTypeName = "example_msgs/msg/Pose2D";
    attribute px : Real; attribute py : Real; attribute theta : Real;
}
item def BatteryMsg specializes RosMessage {
    attribute :>> rosTypeName = "sensor_msgs/msg/BatteryState";
    attribute percentage : Real;
}
item topicPose : PoseMsg;
item topicBattery : BatteryMsg;

occurrence def PoseInPoseMsg :> DataMapping {
    item :>> data : SmoothedPose;
    item :>> wire : PoseMsg;
    bind data.x = wire.px;
    bind data.y = wire.py;
    bind data.heading = wire.theta;
}
occurrence def BatteryInBatteryMsg :> DataMapping {
    item :>> data : BatteryLevel;
    item :>> wire : BatteryMsg;
    bind data.chargePercent = wire.percentage;
}
```

The message definition is the ROS message contract. A named item usage (`topicPose`) is the topic
in this system. Each mapping pairs one kind of data with one message type and binds each field to
the part of the data it holds. The mapping is written once for the pair, and every topic of that
message type that carries that data reuses it.

**Splitting data over topics** follows from this. No message carries the whole `RobotState`. Its
pose part (smoothed) travels in `PoseMsg`, and its battery part travels in `BatteryMsg`. One message
can also carry fields from several parts. Validation reports a message field that its mapping says
nothing about.

## 5. The nodes and the topics between them

```sysml
part robotSoftware : SoftwareSystem {
    part localizer : RosNode, SoftwareProcess {
        attribute :>> nodeNamespace = "/robot/localization";
        out port posePub : RosPublisher { ref :>> topic = topicPose; }
        out port batteryPub : RosPublisher { ref :>> topic = topicBattery; }
    }
    part navigator : RosNode, SoftwareProcess {
        attribute :>> nodeNamespace = "/robot/navigation";
        in port poseSub : RosSubscriber { ref :>> topic = topicPose; }
    }
    part supervisor : RosNode, SoftwareProcess {
        attribute :>> nodeNamespace = "/robot/supervision";
        in port batterySub : RosSubscriber { ref :>> topic = topicBattery; }
    }
    interface poseTopic : RosTopicInterface connect localizer.posePub to navigator.poseSub;
    interface batteryTopic : RosTopicInterface connect localizer.batteryPub to supervisor.batterySub;
}
```

A node is a `RosNode` and also a `SoftwareProcess` or a `SoftwareThread`. Which one is a design
decision: a node composed with others into one process is a thread, and a node that must survive
another node's fault is its own process. Publisher and subscriber ports name the topic they use.
A `RosTopicInterface` connects a publisher to a subscriber. Services and actions follow the same
pattern with `RosServiceInterface` and `RosActionInterface`.

## 6. Which node runs which function

```sysml
allocate driveRobot.estimate to robotSoftware.localizer;
allocate driveRobot.smooth to robotSoftware.localizer;
allocate driveRobot.plan to robotSoftware.navigator;
allocate driveRobot.watch to robotSoftware.supervisor;
```

The two sides now meet:

- `estimate` → `smooth` is inside the localizer, so no topic is needed.
- `smooth` → `plan` crosses from the localizer to the navigator. `poseTopic` carries it, and
  `PoseInPoseMsg` says how the smoothed pose sits in the message.
- `estimate` → `watch` crosses to the supervisor. `batteryTopic` carries it.

If a link between two nodes had no topic, validation would report a data flow that nothing carries.
If you move a function to another node, the topics it needs change, and validation shows which.

## Deploy it

Nodes deploy like any other process: built into a `RosContainerImage`, run in a container on a
`RosContainerRuntime`, on an operating system, on a node. [Model software](software.md) shows that
chain. The repository's
[ROS mobile robot example](https://github.com/memoarchitect/memo/tree/main/examples/ros-mobile-robot)
adds quality-of-service profiles, a service, an action and a full deployment.
