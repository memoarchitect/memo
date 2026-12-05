# ROS 2 extension

Use the ROS extension when the software design needs ROS nodes, topics, services, actions or ROS deployment settings. It specializes the base ontology, Messaging and Containers. It describes these elements in SysML; it does not generate ROS code or configure a running system.

## Elements added by this extension

### Values

| Definition | Parent | What it represents |
| --- | --- | --- |
| <span id="rosdurabilitykind"></span>[`RosDurabilityKind`](../../sysml-api/extensions/ros/src/ros_extension.md#rosdurabilitykind) | Native SysML | ROS durability values: volatile or transientLocal. |
| <span id="rosqosprofile"></span>[`RosQosProfile`](../../sysml-api/extensions/ros/src/ros_extension.md#rosqosprofile) | Native SysML | A quality-of-service value containing durability, deadline, liveliness lease and history depth. |

### Parts

| Definition | Parent | What it represents |
| --- | --- | --- |
| <span id="rosnode"></span>[`RosNode`](../../sysml-api/extensions/ros/src/ros_extension.md#rosnode) | `SoftwareComponent` | A ROS software component with its node namespace, lifecycle setting and executor model. |
| <span id="roscontainerimage"></span>[`RosContainerImage`](../../sysml-api/extensions/ros/src/ros_extension.md#roscontainerimage) | `ContainerImage` | A container image that also records the ROS distribution and workspace overlay. |
| <span id="roscontainerruntime"></span>[`RosContainerRuntime`](../../sysml-api/extensions/ros/src/ros_extension.md#roscontainerruntime) | `ContainerRuntime` | A container runtime that also records the ROS distribution, middleware implementation and domain identifier. |

### Messages

| Definition | Parent | What it represents |
| --- | --- | --- |
| <span id="rosmessage"></span>[`RosMessage`](../../sysml-api/extensions/ros/src/ros_extension.md#rosmessage) (abstract) | `MessagingMessage` | Abstract parent for ROS message definitions, with the ROS type name. |
| <span id="rosservicerequest"></span>[`RosServiceRequest`](../../sysml-api/extensions/ros/src/ros_extension.md#rosservicerequest) (abstract) | `RosMessage` | Abstract payload type for a service request. |
| <span id="rosserviceresponse"></span>[`RosServiceResponse`](../../sysml-api/extensions/ros/src/ros_extension.md#rosserviceresponse) (abstract) | `RosMessage` | Abstract payload type for the corresponding service response. |
| <span id="rosactiongoal"></span>[`RosActionGoal`](../../sysml-api/extensions/ros/src/ros_extension.md#rosactiongoal) (abstract) | `RosMessage` | Abstract payload type for an action goal sent by a client. |
| <span id="rosactionacceptance"></span>[`RosActionAcceptance`](../../sysml-api/extensions/ros/src/ros_extension.md#rosactionacceptance) (abstract) | `RosMessage` | Abstract payload type for the server response that accepts or rejects a goal. |
| <span id="rosactionfeedback"></span>[`RosActionFeedback`](../../sysml-api/extensions/ros/src/ros_extension.md#rosactionfeedback) (abstract) | `RosMessage` | Abstract payload type for progress feedback from an action server. |
| <span id="rosactionresult"></span>[`RosActionResult`](../../sysml-api/extensions/ros/src/ros_extension.md#rosactionresult) (abstract) | `RosMessage` | Abstract payload type for the outcome of an action. |
| <span id="rosactioncancel"></span>[`RosActionCancel`](../../sysml-api/extensions/ros/src/ros_extension.md#rosactioncancel) (abstract) | `RosMessage` | Abstract payload type for a request to cancel an action. |
| <span id="rosactionstatus"></span>[`RosActionStatus`](../../sysml-api/extensions/ros/src/ros_extension.md#rosactionstatus) (abstract) | `RosMessage` | Abstract payload type for an action status report. |

### Ports

| Definition | Parent | What it represents |
| --- | --- | --- |
| <span id="rospublisher"></span>[`RosPublisher`](../../sysml-api/extensions/ros/src/ros_extension.md#rospublisher) | `MessagingPublisher` | A topic publisher that states the quality of service it offers. |
| <span id="rossubscriber"></span>[`RosSubscriber`](../../sysml-api/extensions/ros/src/ros_extension.md#rossubscriber) | `MessagingSubscriber` | A topic subscriber that states the quality of service it requests. |
| <span id="rosserviceclient"></span>[`RosServiceClient`](../../sysml-api/extensions/ros/src/ros_extension.md#rosserviceclient) | `SoftwarePort` | The endpoint that sends a service request and receives a response. |
| <span id="rosserviceserver"></span>[`RosServiceServer`](../../sysml-api/extensions/ros/src/ros_extension.md#rosserviceserver) | `SoftwarePort` | The endpoint that receives a service request and returns a response. |
| <span id="rosactionclient"></span>[`RosActionClient`](../../sysml-api/extensions/ros/src/ros_extension.md#rosactionclient) | `SoftwarePort` | An endpoint that sends goals and cancellation requests, and receives acceptance, feedback, results and status. |
| <span id="rosactionserver"></span>[`RosActionServer`](../../sysml-api/extensions/ros/src/ros_extension.md#rosactionserver) | `SoftwarePort` | An endpoint that receives goals and cancellation requests, and sends acceptance, feedback, results and status. |

### Interfaces

| Definition | Parent | What it represents |
| --- | --- | --- |
| <span id="rostopicinterface"></span>[`RosTopicInterface`](../../sysml-api/extensions/ros/src/ros_extension.md#rostopicinterface) | `MessagingTopicInterface` | A topic connection between a ROS publisher and subscriber. |
| <span id="rosserviceinterface"></span>[`RosServiceInterface`](../../sysml-api/extensions/ros/src/ros_extension.md#rosserviceinterface) | `SoftwareInterface` | An interface carrying the request and response between a service client and server. |
| <span id="rosactioninterface"></span>[`RosActionInterface`](../../sysml-api/extensions/ros/src/ros_extension.md#rosactioninterface) | `SoftwareInterface` | An interface carrying the six action message families between a client and server. |

### Execution states

| Definition | Parent | What it represents |
| --- | --- | --- |
| <span id="rosactionexecution"></span>[`RosActionExecution`](../../sysml-api/extensions/ros/src/ros_extension.md#rosactionexecution) (abstract) | `MemoState` | Abstract parent for the execution states of a ROS action. |
| <span id="rosactionaccepted"></span>[`RosActionAccepted`](../../sysml-api/extensions/ros/src/ros_extension.md#rosactionaccepted) | `RosActionExecution` | The state in which the server has accepted the goal. |
| <span id="rosactionexecuting"></span>[`RosActionExecuting`](../../sysml-api/extensions/ros/src/ros_extension.md#rosactionexecuting) | `RosActionExecution` | The state in which the server is performing the action. |
| <span id="rosactioncanceling"></span>[`RosActionCanceling`](../../sysml-api/extensions/ros/src/ros_extension.md#rosactioncanceling) | `RosActionExecution` | The state in which cancellation is in progress. |
| <span id="rosactionsucceeded"></span>[`RosActionSucceeded`](../../sysml-api/extensions/ros/src/ros_extension.md#rosactionsucceeded) | `RosActionExecution` | The terminal state for successful completion. |
| <span id="rosactioncanceled"></span>[`RosActionCanceled`](../../sysml-api/extensions/ros/src/ros_extension.md#rosactioncanceled) | `RosActionExecution` | The terminal state for a canceled action. |
| <span id="rosactionaborted"></span>[`RosActionAborted`](../../sysml-api/extensions/ros/src/ros_extension.md#rosactionaborted) | `RosActionExecution` | The terminal state for an action that the server aborted. |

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
