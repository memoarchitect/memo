# ROS 2 extension

<!-- layer-element-overview:start -->
[![All definitions in the ros extension, grouped by purpose, with their SysML kinds and parent types.](../../assets/ontology/elements-extension-ros.svg){ .memo-presentation-graphic }](../../assets/ontology/elements-extension-ros.svg)

[How to read the diagrams](../foundations/index.md#how-to-read-the-figures). Dashed cards show parent types defined outside the group. Each card names its direct parents.

[Open the diagram](../../assets/ontology/elements-extension-ros.svg) · [Download the editable diagrams](../../assets/ontology/extension-element-overviews.drawio)
<!-- layer-element-overview:end -->

<!-- element-reference:start -->
## Element reference

### Nodes and messages

| Element | Description | Declaration |
| --- | --- | --- |
| <span id="rosnode"></span>[`RosNode`](#rosnode) | A ROS software component with its node namespace, lifecycle setting and executor model. | [API](../../sysml-api/extensions/ros/src/ros_extension.md#rosnode) |
| <span id="rosmessage"></span>[`RosMessage`](#rosmessage) | Abstract parent for ROS message definitions, with the ROS type name. | [API](../../sysml-api/extensions/ros/src/ros_extension.md#rosmessage) |

### Topics

| Element | Description | Declaration |
| --- | --- | --- |
| <span id="rospublisher"></span>[`RosPublisher`](#rospublisher) | A topic publisher that states the quality of service it offers. | [API](../../sysml-api/extensions/ros/src/ros_extension.md#rospublisher) |
| <span id="rossubscriber"></span>[`RosSubscriber`](#rossubscriber) | A topic subscriber that states the quality of service it requests. | [API](../../sysml-api/extensions/ros/src/ros_extension.md#rossubscriber) |
| <span id="rostopicinterface"></span>[`RosTopicInterface`](#rostopicinterface) | A topic connection between a ROS publisher and subscriber. | [API](../../sysml-api/extensions/ros/src/ros_extension.md#rostopicinterface) |

### Services

| Element | Description | Declaration |
| --- | --- | --- |
| <span id="rosservicerequest"></span>[`RosServiceRequest`](#rosservicerequest) | Abstract payload type for a service request. | [API](../../sysml-api/extensions/ros/src/ros_extension.md#rosservicerequest) |
| <span id="rosserviceresponse"></span>[`RosServiceResponse`](#rosserviceresponse) | Abstract payload type for the corresponding service response. | [API](../../sysml-api/extensions/ros/src/ros_extension.md#rosserviceresponse) |
| <span id="rosserviceclient"></span>[`RosServiceClient`](#rosserviceclient) | The endpoint that sends a service request and receives a response. | [API](../../sysml-api/extensions/ros/src/ros_extension.md#rosserviceclient) |
| <span id="rosserviceserver"></span>[`RosServiceServer`](#rosserviceserver) | The endpoint that receives a service request and returns a response. | [API](../../sysml-api/extensions/ros/src/ros_extension.md#rosserviceserver) |
| <span id="rosserviceinterface"></span>[`RosServiceInterface`](#rosserviceinterface) | An interface carrying the request and response between a service client and server. | [API](../../sysml-api/extensions/ros/src/ros_extension.md#rosserviceinterface) |

### Actions

| Element | Description | Declaration |
| --- | --- | --- |
| <span id="rosactiongoal"></span>[`RosActionGoal`](#rosactiongoal) | Abstract payload type for an action goal sent by a client. | [API](../../sysml-api/extensions/ros/src/ros_extension.md#rosactiongoal) |
| <span id="rosactionacceptance"></span>[`RosActionAcceptance`](#rosactionacceptance) | Abstract payload type for the server response that accepts or rejects a goal. | [API](../../sysml-api/extensions/ros/src/ros_extension.md#rosactionacceptance) |
| <span id="rosactionfeedback"></span>[`RosActionFeedback`](#rosactionfeedback) | Abstract payload type for progress feedback from an action server. | [API](../../sysml-api/extensions/ros/src/ros_extension.md#rosactionfeedback) |
| <span id="rosactionresult"></span>[`RosActionResult`](#rosactionresult) | Abstract payload type for the outcome of an action. | [API](../../sysml-api/extensions/ros/src/ros_extension.md#rosactionresult) |
| <span id="rosactioncancel"></span>[`RosActionCancel`](#rosactioncancel) | Abstract payload type for a request to cancel an action. | [API](../../sysml-api/extensions/ros/src/ros_extension.md#rosactioncancel) |
| <span id="rosactionstatus"></span>[`RosActionStatus`](#rosactionstatus) | Abstract payload type for an action status report. | [API](../../sysml-api/extensions/ros/src/ros_extension.md#rosactionstatus) |
| <span id="rosactionclient"></span>[`RosActionClient`](#rosactionclient) | An endpoint that sends goals and cancellation requests, and receives acceptance, feedback, results and status. | [API](../../sysml-api/extensions/ros/src/ros_extension.md#rosactionclient) |
| <span id="rosactionserver"></span>[`RosActionServer`](#rosactionserver) | An endpoint that receives goals and cancellation requests, and sends acceptance, feedback, results and status. | [API](../../sysml-api/extensions/ros/src/ros_extension.md#rosactionserver) |
| <span id="rosactioninterface"></span>[`RosActionInterface`](#rosactioninterface) | An interface carrying the six action message families between a client and server. | [API](../../sysml-api/extensions/ros/src/ros_extension.md#rosactioninterface) |

### Action execution states

| Element | Description | Declaration |
| --- | --- | --- |
| <span id="rosactionexecution"></span>[`RosActionExecution`](#rosactionexecution) | Abstract parent for the execution states of a ROS action. | [API](../../sysml-api/extensions/ros/src/ros_extension.md#rosactionexecution) |
| <span id="rosactionaccepted"></span>[`RosActionAccepted`](#rosactionaccepted) | The state in which the server has accepted the goal. | [API](../../sysml-api/extensions/ros/src/ros_extension.md#rosactionaccepted) |
| <span id="rosactionexecuting"></span>[`RosActionExecuting`](#rosactionexecuting) | The state in which the server is performing the action. | [API](../../sysml-api/extensions/ros/src/ros_extension.md#rosactionexecuting) |
| <span id="rosactioncanceling"></span>[`RosActionCanceling`](#rosactioncanceling) | The state in which cancellation is in progress. | [API](../../sysml-api/extensions/ros/src/ros_extension.md#rosactioncanceling) |
| <span id="rosactionsucceeded"></span>[`RosActionSucceeded`](#rosactionsucceeded) | The terminal state for successful completion. | [API](../../sysml-api/extensions/ros/src/ros_extension.md#rosactionsucceeded) |
| <span id="rosactioncanceled"></span>[`RosActionCanceled`](#rosactioncanceled) | The terminal state for a canceled action. | [API](../../sysml-api/extensions/ros/src/ros_extension.md#rosactioncanceled) |
| <span id="rosactionaborted"></span>[`RosActionAborted`](#rosactionaborted) | The terminal state for an action that the server aborted. | [API](../../sysml-api/extensions/ros/src/ros_extension.md#rosactionaborted) |

### Quality of service

| Element | Description | Declaration |
| --- | --- | --- |
| <span id="rosdurabilitykind"></span>[`RosDurabilityKind`](#rosdurabilitykind) | ROS durability values: volatile or transientLocal. | [API](../../sysml-api/extensions/ros/src/ros_extension.md#rosdurabilitykind) |
| <span id="rosqosprofile"></span>[`RosQosProfile`](#rosqosprofile) | A quality-of-service value containing durability, deadline, liveliness lease and history depth. | [API](../../sysml-api/extensions/ros/src/ros_extension.md#rosqosprofile) |

### Deployment

| Element | Description | Declaration |
| --- | --- | --- |
| <span id="roscontainerimage"></span>[`RosContainerImage`](#roscontainerimage) | A container image that also records the ROS distribution and workspace overlay. | [API](../../sysml-api/extensions/ros/src/ros_extension.md#roscontainerimage) |
| <span id="roscontainerruntime"></span>[`RosContainerRuntime`](#roscontainerruntime) | A container runtime that also records the ROS distribution, middleware implementation and domain identifier. | [API](../../sysml-api/extensions/ros/src/ros_extension.md#roscontainerruntime) |

The [SysML reference](../../sysml-api/index.md) lists each definition’s direct and inherited features, including its parent types.
<!-- element-reference:end -->

Use the ROS extension when the software design needs ROS nodes, topics, services, actions or ROS deployment settings. It specializes the base ontology, Messaging and Containers. It describes these elements in SysML; it does not generate ROS code or configure a running system.

## Import the extension

Use the public package `memo_extension_ros`. Its source is in `extensions/ros/src/`. Make the base ontology and this source available to your SysML compiler. The ROS package publicly imports Messaging and Containers.

## Choose the communication pattern

Use a **topic** for publication and subscription: `RosPublisher`, `RosSubscriber` and `RosTopicInterface`. The publisher records `offeredQos`; the subscriber records `requestedQos`. Both use `RosQosProfile`, which holds durability, deadline, liveliness lease and history depth. Durations use typed units despite the `Ms` suffix in their field names.

Use a **service** for a request and response: specialize `RosServiceRequest` and `RosServiceResponse`, then use client and server ports connected through `RosServiceInterface`.

Use an **action** for a goal with feedback, cancellation and a result. Specialize the six action payload families and connect `RosActionClient` and `RosActionServer` through `RosActionInterface`. Its native flows carry goals, acceptance, feedback, cancellation, results and status.

```sysml
package observation_ros {
    public import memo_extension_ros::*;
    item def ObservationMessage specializes RosMessage {
        attribute :>> rosTypeName = "example_msgs/msg/Observation";
        attribute :>> messageSchema = "observation-v1";
    }
    part observationNode : RosNode {
        attribute :>> nodeNamespace = "/observations";
        attribute :>> lifecycleManaged = true;
        attribute :>> executorModel = "Single-threaded";
    }
}
```

This declares a concrete message type and a node. Ports and interfaces must be declared to describe communication between nodes. The repository’s [ROS worked example](https://github.com/memoarchitect/memo/tree/main/examples/ros-mobile-robot) shows the extension in a model.

## Represent execution and deployment

The action execution state family supplies accepted, executing, canceling, succeeded, canceled and aborted state definitions. Use native SysML transitions to connect state usages; these definitions alone do not declare a transition sequence.

Use `RosContainerImage` for a built ROS image and `RosContainerRuntime` for its execution environment. They inherit the container fields and add ROS settings. The runtime records `rmwImplementation` and `rosDomainId`; the image records `workspaceOverlay`. Both record `rosDistribution`. Deployment uses the base [Realization relationships](../realization.md).
