# ROS 2

A mobile robot needs its position and heading to plan its next move. One ROS 2 **node**, the localizer, estimates the robot’s pose. A second node, the navigator, uses that pose to plan the motion. How does the estimate get from one node to the other?

[Topics](#from-one-node-to-another) · [QoS](#qos) · [Services](#service) · [Actions](#action) · [Deployment](#represent-execution-and-deployment)

## From one node to another

The localizer publishes a **message** each time it has a new pose. A **topic** is the named channel for those messages. The navigator subscribes to that topic so it can receive updates.

[![The localizer publishes PoseMsg messages on topicPose. The navigator subscribes to that topic. The heading of 1.18 radians travels in the theta field.](../../assets/modeling/ros-concepts.svg){ .memo-presentation-graphic }](../../assets/modeling/ros-concepts.svg)

Read the top row from left to right. The arrow shows the direction of data flow. The lower row follows one value through the same exchange.

1. **Produce the data.** The localizer smooths the pose estimate. In this example, the resulting `heading` is 1.18 radians.
2. **Publish a message.** The `posePub` publisher sends a `PoseMsg` on `topicPose`. The message carries the position in `px` and `py` and the heading in `theta`.
3. **Use the data.** The navigator receives the message through its `poseSub` subscriber. The motion planner uses the heading of 1.18 radians.

### How MEMO represents the exchange

| Concept | In the robot model |
| --- | --- |
| Node | `localizer` and `navigator` are parts of type `RosNode`. |
| Message type | `PoseMsg` specializes `RosMessage` and defines the three fields. |
| Topic | Both ports refer to the same item, `topicPose : PoseMsg`. |
| Endpoints | The localizer owns `posePub : RosPublisher`. The navigator owns `poseSub : RosSubscriber`. |
| Data flow | `poseTopic : RosTopicInterface` connects the ports. It inherits the flow from the publisher’s payload to the subscriber’s payload. |

The model uses two similar names. `topicPose` identifies **what the ports share**. `poseTopic` identifies **which ports connect**. A second subscriber can refer to the same topic through another connection.

[See the SysML for the nodes and topics](../../modeling/ros.md#5-the-nodes-and-the-topics-between-them) · [Trace the same reading to three nodes](../../modeling/ros.md#7-trace-a-reading-through-the-system) · [Element reference](#element-reference)

## Import the package

The optional ROS 2 package extends [Messaging](messaging.md). It describes the design in SysML v2. It does not generate ROS code or configure a running system.

Import `memo_middleware_ros` or `memo::middleware::ros` explicitly. The base import `memo::*` alone does not include ROS. The ROS package publicly imports `memo_middleware_messaging`.

## Choose the communication pattern

Use a **topic** for publication and subscription: `RosPublisher`, `RosSubscriber` and `RosTopicInterface`. The publisher records `offeredQos`; the subscriber records `requestedQos`. Both use `RosQosProfile`, which holds durability, deadline, liveliness lease and history depth. Durations use typed units despite the `Ms` suffix in their field names.

Use a [service](#service) when the caller needs one answer. Use an [action](#action) when the caller needs to follow a task over time or request cancellation.

### Define a message and a node

[![The sample defines a message schema and a node. It declares no communication path yet.](../../assets/modeling/observation-message.svg){ .memo-presentation-graphic }](../../assets/modeling/observation-message.svg)

```sysml
package observation_ros {
    private import memo::*;
    public import memo_middleware_ros::*;
    item def ObservationMessage specializes RosMessage {
        attribute :>> rosTypeName = "example_msgs/msg/Observation";
        attribute :>> messageSchema = "observation-v1";
    }
    part observationNode : RosNode, SoftwareThread {
        attribute :>> nodeNamespace = "/observations";
        attribute :>> lifecycleManaged = true;
        attribute :>> executorModel = "Single-threaded";
    }
}
```

This declares a concrete message type and a node. Ports and interfaces must be declared to describe communication between nodes. [Model ROS 2 software](../../modeling/ros.md) works through a complete example, from the data and the functions to the topics that carry it. The repository’s [ROS worked example](https://github.com/memoarchitect/memo/tree/main/examples/ros-mobile-robot) shows the package in a complete compute-node deployment model.

## How publisher and subscriber QoS interact { #qos }

The navigator needs fresh poses to plan motion. A recorder that starts later also wants the last pose from before it joined. Can one publisher serve both nodes?

Each publisher **offers** a quality of service (QoS). Each subscriber **requests** the minimum service it needs. ROS 2 checks each pair independently. Assume the topic name, type and all other matching policies agree.

[![The volatile publisher matches the navigator. The recorder requests transient local durability, so it receives no poses.](../../assets/modeling/ros-qos.svg){ .memo-presentation-graphic }](../../assets/modeling/ros-qos.svg)

### Offer a stream of new poses

The localizer offers volatile durability. A subscriber that joins later can receive new messages. It cannot rely on receiving earlier poses. The localizer also offers to publish at least once every 50 ms.

```sysml
--8<-- "docs/assets/modeling/pose-qos.sysml:publisher"
```

### Compare the two deadlines

The navigator accepts a gap of up to 100 ms between updates. The publisher offers a maximum gap of 50 ms. The pair can match because the offered duration is less than or equal to the requested duration.

[![A 50 ms offer meets a 100 ms deadline. A subscriber requesting 25 ms cannot match that offer.](../../assets/modeling/ros-deadline.svg){ .memo-presentation-graphic }](../../assets/modeling/ros-deadline.svg)

```sysml
--8<-- "docs/assets/modeling/pose-qos.sysml:subscriber"
```

| Policy | Publisher offers | Navigator requests | How to read the values |
| --- | --- | --- | --- |
| Durability | Volatile | Volatile | Both accept new samples only. |
| Deadline | 50 ms | 100 ms | The offer meets the maximum interval. |
| Liveliness lease | 200 ms | 300 ms | The publisher promises to assert liveliness within the requested interval. |
| History depth | 5 | 2 | With keep-last history, each endpoint sets its own queue depth. The depths can differ. |

A missed deadline after a match is a timing event. An incompatible deadline prevents the match, even if the publisher happens to send data more frequently.

### Diagnose a subscriber that receives nothing

The recorder requests transient local durability. A volatile publisher cannot supply that guarantee. The recorder receives **neither earlier nor new poses** from this publisher. The navigator continues to receive new poses.

```sysml
--8<-- "docs/assets/modeling/pose-qos.sysml:incompatible"
```

If the recorder needs an earlier pose, change the publisher’s durability to `RosDurabilityKind::transientLocal` and retain enough history. The navigator can keep its volatile request. If the recorder only needs future samples, change its request to `volatile` instead.

The SysML interface records the intended connection. A successful SysML check does not prove that running endpoints match. Compare their QoS profiles with `ros2 topic info --verbose` followed by the deployed topic name. Check for incompatible QoS events on both endpoints. MEMO’s `RosQosProfile` covers the four fields above. Also check the [ROS 2 compatibility tables](https://docs.ros.org/en/rolling/ROS-Framework/interfaces/topics/About-Quality-of-Service-Settings.html) for policies such as reliability.

[Download the SysML example with both subscribers](../../assets/modeling/pose-qos.sysml)

## Service — is station B available? { #service }

Before dispatching the robot, the dispatcher asks the station directory whether station B is available. The dispatcher is the **client**. The directory is the **server**. Read the arrows from top to bottom.

[![The dispatcher sends station B in a request. The directory returns true in its response.](../../assets/modeling/ros-service.svg){ .memo-presentation-graphic }](../../assets/modeling/ros-service.svg)

The request identifies the station. The response reports its availability at the time of the check. A positive response leaves the robot where it is. The dispatcher sends a separate goal to start the trip.

### Model the request and response

Both ports use the service name `/station_available`. The client sends `StationRequest` and receives `StationResponse`. The server reverses those directions. One `RosServiceInterface` supplies both flows.

```sysml
--8<-- "docs/assets/modeling/robot-requests.sysml:lookup"
```

The instance `dispatcher` has type `DeliveryDispatcher`. The next step defines that type by adding an action client to `Dispatcher`. [Download the complete service and action model](../../assets/modeling/robot-requests.sysml) to see both examples in one package.

## Action — drive to station B { #action }

The dispatcher sends the navigator a **goal** to reach station B. The navigator accepts the goal and starts the trip. Acceptance tells the dispatcher that the navigator will attempt the trip. Only the final **result** tells it whether the robot arrived.

[![The navigator accepts the goal, reports 12 m and then 3 m remaining, and confirms arrival at station B.](../../assets/modeling/ros-action.svg){ .memo-presentation-graphic }](../../assets/modeling/ros-action.svg)

The navigator sends **feedback** twice during this trip. The distance falls from 12 m to 3 m. Both updates belong to the same goal. At the destination, the navigator returns `reached = true`.

### Define the action messages

The goal and the earlier service request both contain `stationId`. The service uses it to look up a station. The action uses it as the destination. The feedback and result types distinguish the distance remaining from the outcome of the trip.

```sysml
--8<-- "docs/assets/modeling/robot-requests.sysml:payloads"
```

### Connect the action client and server

The following diagram shows all six message directions. Each row represents a flow that the interface supports. The rows can occur at different times.

[![The client sends goals and cancellation requests. The server sends acceptance, feedback, results and status.](../../assets/modeling/ros-action-ports.svg){ .memo-presentation-graphic }](../../assets/modeling/ros-action-ports.svg)

If the destination changes during the trip, the dispatcher can request cancellation through `cancel`. The request alone does not confirm that the robot has stopped. The server reports the goal’s state through `actionStatus`. For example, the state can change from executing to canceling and then to canceled.

```sysml
--8<-- "docs/assets/modeling/robot-requests.sysml:travel"
```

Both ports use `/drive_to_station`. The `RosActionInterface` supplies the flows between them. The example shows one successful trip. To specify which state changes the design permits, add SysML transitions.

## Represent execution and deployment

The action execution state family supplies accepted, executing, canceling, succeeded, canceled and aborted state definitions. Use native SysML transitions to connect state usages; these definitions alone do not declare a transition sequence.

Use `RosContainerImage` for a built ROS image and `RosContainerRuntime` for its execution environment. They specialize core `ContainerImage` and `ContainerRuntime`, adding `rosDistribution`, `workspaceOverlay`, `rmwImplementation` and `rosDomainId`. In the [robot deployment](../../modeling/ros.md#8-put-the-localizer-and-navigator-in-separate-containers), `PackagedIn` links the navigator to its image. `DeployedOn` identifies the processor where that image is installed. `RunsOn` links the running navigator to its container.

<!-- element-reference:start -->
## Element reference

<!-- layer-element-overview:start -->
[![All definitions in the ros package, grouped by purpose, with their SysML kinds and parent types.](../../assets/ontology/elements-middleware-ros.svg){ .memo-presentation-graphic }](../../assets/ontology/elements-middleware-ros.svg)

[How to read the diagrams](../foundations/index.md#how-to-read-the-figures). Dashed cards show parent types defined outside the group. Each card names its direct parents.

[Open the diagram](../../assets/ontology/elements-middleware-ros.svg) · [Download the editable diagrams](../../assets/ontology/extension-element-overviews.drawio)
<!-- layer-element-overview:end -->

### Nodes and messages

| Element | Description | Declaration |
| --- | --- | --- |
| <span id="rosnode"></span>[`RosNode`](#rosnode) | A ROS software component with its node namespace, lifecycle setting and executor model. | [API](../../sysml-api/middleware/ros/memo_middleware_ros.md#rosnode) |
| <span id="rosmessage"></span>[`RosMessage`](#rosmessage) | Abstract parent for ROS message definitions, with the ROS type name. | [API](../../sysml-api/middleware/ros/memo_middleware_ros.md#rosmessage) |

### Topics

| Element | Description | Declaration |
| --- | --- | --- |
| <span id="rospublisher"></span>[`RosPublisher`](#rospublisher) | A topic publisher that states the quality of service it offers. | [API](../../sysml-api/middleware/ros/memo_middleware_ros.md#rospublisher) |
| <span id="rossubscriber"></span>[`RosSubscriber`](#rossubscriber) | A topic subscriber that states the quality of service it requests. | [API](../../sysml-api/middleware/ros/memo_middleware_ros.md#rossubscriber) |
| <span id="rostopicinterface"></span>[`RosTopicInterface`](#rostopicinterface) | A topic connection between a ROS publisher and subscriber. | [API](../../sysml-api/middleware/ros/memo_middleware_ros.md#rostopicinterface) |

### Services

| Element | Description | Declaration |
| --- | --- | --- |
| <span id="rosservicerequest"></span>[`RosServiceRequest`](#rosservicerequest) | Abstract payload type for a service request. | [API](../../sysml-api/middleware/ros/memo_middleware_ros.md#rosservicerequest) |
| <span id="rosserviceresponse"></span>[`RosServiceResponse`](#rosserviceresponse) | Abstract payload type for the corresponding service response. | [API](../../sysml-api/middleware/ros/memo_middleware_ros.md#rosserviceresponse) |
| <span id="rosserviceclient"></span>[`RosServiceClient`](#rosserviceclient) | The endpoint that sends a service request and receives a response. | [API](../../sysml-api/middleware/ros/memo_middleware_ros.md#rosserviceclient) |
| <span id="rosserviceserver"></span>[`RosServiceServer`](#rosserviceserver) | The endpoint that receives a service request and returns a response. | [API](../../sysml-api/middleware/ros/memo_middleware_ros.md#rosserviceserver) |
| <span id="rosserviceinterface"></span>[`RosServiceInterface`](#rosserviceinterface) | An interface carrying the request and response between a service client and server. | [API](../../sysml-api/middleware/ros/memo_middleware_ros.md#rosserviceinterface) |

### Actions

| Element | Description | Declaration |
| --- | --- | --- |
| <span id="rosactiongoal"></span>[`RosActionGoal`](#rosactiongoal) | Abstract payload type for an action goal sent by a client. | [API](../../sysml-api/middleware/ros/memo_middleware_ros.md#rosactiongoal) |
| <span id="rosactionacceptance"></span>[`RosActionAcceptance`](#rosactionacceptance) | Abstract payload type for the server response that accepts or rejects a goal. | [API](../../sysml-api/middleware/ros/memo_middleware_ros.md#rosactionacceptance) |
| <span id="rosactionfeedback"></span>[`RosActionFeedback`](#rosactionfeedback) | Abstract payload type for progress feedback from an action server. | [API](../../sysml-api/middleware/ros/memo_middleware_ros.md#rosactionfeedback) |
| <span id="rosactionresult"></span>[`RosActionResult`](#rosactionresult) | Abstract payload type for the outcome of an action. | [API](../../sysml-api/middleware/ros/memo_middleware_ros.md#rosactionresult) |
| <span id="rosactioncancel"></span>[`RosActionCancel`](#rosactioncancel) | Abstract payload type for a request to cancel an action. | [API](../../sysml-api/middleware/ros/memo_middleware_ros.md#rosactioncancel) |
| <span id="rosactionstatus"></span>[`RosActionStatus`](#rosactionstatus) | Abstract payload type for an action status report. | [API](../../sysml-api/middleware/ros/memo_middleware_ros.md#rosactionstatus) |
| <span id="rosactionclient"></span>[`RosActionClient`](#rosactionclient) | An endpoint that sends goals and cancellation requests, and receives acceptance, feedback, results and status. | [API](../../sysml-api/middleware/ros/memo_middleware_ros.md#rosactionclient) |
| <span id="rosactionserver"></span>[`RosActionServer`](#rosactionserver) | An endpoint that receives goals and cancellation requests, and sends acceptance, feedback, results and status. | [API](../../sysml-api/middleware/ros/memo_middleware_ros.md#rosactionserver) |
| <span id="rosactioninterface"></span>[`RosActionInterface`](#rosactioninterface) | An interface carrying the six action message families between a client and server. | [API](../../sysml-api/middleware/ros/memo_middleware_ros.md#rosactioninterface) |

### Action execution states

| Element | Description | Declaration |
| --- | --- | --- |
| <span id="rosactionexecution"></span>[`RosActionExecution`](#rosactionexecution) | Abstract parent for the execution states of a ROS action. | [API](../../sysml-api/middleware/ros/memo_middleware_ros.md#rosactionexecution) |
| <span id="rosactionaccepted"></span>[`RosActionAccepted`](#rosactionaccepted) | The state in which the server has accepted the goal. | [API](../../sysml-api/middleware/ros/memo_middleware_ros.md#rosactionaccepted) |
| <span id="rosactionexecuting"></span>[`RosActionExecuting`](#rosactionexecuting) | The state in which the server is performing the action. | [API](../../sysml-api/middleware/ros/memo_middleware_ros.md#rosactionexecuting) |
| <span id="rosactioncanceling"></span>[`RosActionCanceling`](#rosactioncanceling) | The state in which cancellation is in progress. | [API](../../sysml-api/middleware/ros/memo_middleware_ros.md#rosactioncanceling) |
| <span id="rosactionsucceeded"></span>[`RosActionSucceeded`](#rosactionsucceeded) | The terminal state for successful completion. | [API](../../sysml-api/middleware/ros/memo_middleware_ros.md#rosactionsucceeded) |
| <span id="rosactioncanceled"></span>[`RosActionCanceled`](#rosactioncanceled) | The terminal state for a canceled action. | [API](../../sysml-api/middleware/ros/memo_middleware_ros.md#rosactioncanceled) |
| <span id="rosactionaborted"></span>[`RosActionAborted`](#rosactionaborted) | The terminal state for an action that the server aborted. | [API](../../sysml-api/middleware/ros/memo_middleware_ros.md#rosactionaborted) |

### Quality of service

| Element | Description | Declaration |
| --- | --- | --- |
| <span id="rosdurabilitykind"></span>[`RosDurabilityKind`](#rosdurabilitykind) | ROS durability values: volatile or transientLocal. | [API](../../sysml-api/middleware/ros/memo_middleware_ros.md#rosdurabilitykind) |
| <span id="rosqosprofile"></span>[`RosQosProfile`](#rosqosprofile) | A quality-of-service value containing durability, deadline, liveliness lease and history depth. | [API](../../sysml-api/middleware/ros/memo_middleware_ros.md#rosqosprofile) |

### Deployment

| Element | Description | Declaration |
| --- | --- | --- |
| <span id="roscontainerimage"></span>[`RosContainerImage`](#roscontainerimage) | A container image that also records the ROS distribution and workspace overlay. | [API](../../sysml-api/middleware/ros/memo_middleware_ros.md#roscontainerimage) |
| <span id="roscontainerruntime"></span>[`RosContainerRuntime`](#roscontainerruntime) | A container runtime that also records the ROS distribution, middleware implementation and domain identifier. | [API](../../sysml-api/middleware/ros/memo_middleware_ros.md#roscontainerruntime) |

The [SysML reference](../../sysml-api/index.md) lists each definition’s direct and inherited features, including its parent types.
<!-- element-reference:end -->
