// Opt-in ROS 2 (Robot Operating System 2) package inside the MEMO ontology.
//
// Models ROS 2 nodes, messages, topics, quality of service, services, actions,
// and ROS-specific container deployment without adding a single new base
// relation: `BuildsInto`, `DeploysTo`, and `DeployedOn` are reused directly
// from `memo_architecture_realization_deployment`.
//
// Import explicitly (`public import memo_middleware_ros::*;` or
// `public import memo::middleware::ros::*;`) in projects that use ROS 2;
// `memo_middleware_ros` publicly re-exports `memo_middleware_messaging`.
package memo_middleware_ros {
    @memo_core_common::MemoIdentity { :>> label = "ROS 2"; }

    private import memo_core_stdlib_quantities::*;
    private import ScalarValues::*;

    private import memo_core_common::*;
    private import memo_core_enumerations::*;
    private import memo_architecture_functional_behavior::*;
    private import memo_architecture_implementation_software_interfaces::*;
    private import memo_architecture_implementation_software_structure::*;
    private import memo_architecture_implementation_software_runtime::*;
    private import memo_architecture_realization_deployment::*;
    public import memo_middleware_messaging::*;

    // ── Quality of service ──────────────────────────────────────────────

    // TRANSIENT_LOCAL replays the last samples to a late-joining subscriber;
    // VOLATILE does not.
    enum def RosDurabilityKind {
        enum volatile;
        enum transientLocal;
    }

    attribute def RosQosProfile {
        attribute durability : RosDurabilityKind;
        attribute deadlineMs : DurationValue;
        attribute livelinessLeaseMs : DurationValue;
        attribute historyDepth : Integer;
    }

    // ── Nodes, messages, topics, and endpoint roles ────────────────────

    // A ROS 2 node. Its AADL runtime category is deliberately not fixed to
    // Process vs. Thread: a node may run as its own process or be composed
    // with others into a single container process.
    part def RosNode specializes SoftwareComponent {
        @MemoIdentity { :>> label = "ROS node"; }
        attribute nodeNamespace : String;
        attribute lifecycleManaged : Boolean;
        attribute executorModel : String;
    }

    abstract item def RosMessage specializes MessagingMessage {
        @MemoIdentity { :>> label = "ROS message"; }
        attribute rosTypeName : String;
    }

    port def RosPublisher specializes MessagingPublisher {
        @MemoIdentity { :>> label = "ROS publisher"; }
        attribute offeredQos : RosQosProfile;
    }

    port def RosSubscriber specializes MessagingSubscriber {
        @MemoIdentity { :>> label = "ROS subscriber"; }
        attribute requestedQos : RosQosProfile;
    }

    interface def RosTopicInterface specializes MessagingTopicInterface {
        @MemoIdentity { :>> label = "ROS topic interface"; }
        end rosPublisher : RosPublisher :>> publisher;
        end rosSubscriber : RosSubscriber :>> subscriber;
        attribute :>> direction default DirectionKind::output;
    }

    // ── Services: one correlated request/reply contract ────────────────
    abstract item def RosServiceRequest specializes RosMessage {
        @MemoIdentity { :>> label = "ROS service request"; }
    }
    abstract item def RosServiceResponse specializes RosMessage {
        @MemoIdentity { :>> label = "ROS service response"; }
    }

    port def RosServiceClient specializes SoftwarePort {
        @MemoIdentity { :>> label = "ROS service client"; }
        out item request : RosServiceRequest;
        in item response : RosServiceResponse;
        attribute serviceName : String;
    }

    port def RosServiceServer specializes SoftwarePort {
        @MemoIdentity { :>> label = "ROS service server"; }
        in item request : RosServiceRequest;
        out item response : RosServiceResponse;
        attribute serviceName : String;
    }

    interface def RosServiceInterface specializes SoftwareInterface {
        @MemoIdentity { :>> label = "ROS service interface"; }
        end client : RosServiceClient :>> source;
        end server : RosServiceServer :>> target;
        flow rosServiceRequestFlow of RosServiceRequest from client.request to server.request;
        flow rosServiceResponseFlow of RosServiceResponse from server.response to client.response;
    }

    // ── Actions: long-running goal protocol ─────────────────────────────
    abstract item def RosActionGoal specializes RosMessage {
        @MemoIdentity { :>> label = "ROS action goal"; }
    }
    abstract item def RosActionAcceptance specializes RosMessage {
        @MemoIdentity { :>> label = "ROS action acceptance"; }
    }
    abstract item def RosActionFeedback specializes RosMessage {
        @MemoIdentity { :>> label = "ROS action feedback"; }
    }
    abstract item def RosActionResult specializes RosMessage {
        @MemoIdentity { :>> label = "ROS action result"; }
    }
    abstract item def RosActionCancel specializes RosMessage {
        @MemoIdentity { :>> label = "ROS action cancel"; }
    }
    abstract item def RosActionStatus specializes RosMessage {
        @MemoIdentity { :>> label = "ROS action status"; }
    }

    port def RosActionClient specializes SoftwarePort {
        @MemoIdentity { :>> label = "ROS action client"; }
        out item goal : RosActionGoal;
        in item acceptance : RosActionAcceptance;
        in item feedback : RosActionFeedback;
        in item result : RosActionResult;
        out item cancel : RosActionCancel;
        in item actionStatus : RosActionStatus;
        attribute actionName : String;
    }

    port def RosActionServer specializes SoftwarePort {
        @MemoIdentity { :>> label = "ROS action server"; }
        in item goal : RosActionGoal;
        out item acceptance : RosActionAcceptance;
        out item feedback : RosActionFeedback;
        out item result : RosActionResult;
        in item cancel : RosActionCancel;
        out item actionStatus : RosActionStatus;
        attribute actionName : String;
    }

    interface def RosActionInterface specializes SoftwareInterface {
        @MemoIdentity { :>> label = "ROS action interface"; }
        end client : RosActionClient :>> source;
        end server : RosActionServer :>> target;
        flow rosActionGoalFlow of RosActionGoal from client.goal to server.goal;
        flow rosActionAcceptanceFlow of RosActionAcceptance from server.acceptance to client.acceptance;
        flow rosActionFeedbackFlow of RosActionFeedback from server.feedback to client.feedback;
        flow rosActionCancelFlow of RosActionCancel from client.cancel to server.cancel;
        flow rosActionResultFlow of RosActionResult from server.result to client.result;
        flow rosActionStatusFlow of RosActionStatus from server.actionStatus to client.actionStatus;
    }

    abstract state def RosActionExecution specializes MemoState {
        @MemoIdentity { :>> label = "ROS action execution"; }
    }
    state def RosActionAccepted specializes RosActionExecution {
        @MemoIdentity { :>> label = "ROS action accepted"; }
    }
    state def RosActionExecuting specializes RosActionExecution {
        @MemoIdentity { :>> label = "ROS action executing"; }
    }
    state def RosActionCanceling specializes RosActionExecution {
        @MemoIdentity { :>> label = "ROS action canceling"; }
    }
    state def RosActionSucceeded specializes RosActionExecution {
        @MemoIdentity { :>> label = "ROS action succeeded"; }
    }
    state def RosActionCanceled specializes RosActionExecution {
        @MemoIdentity { :>> label = "ROS action canceled"; }
    }
    state def RosActionAborted specializes RosActionExecution {
        @MemoIdentity { :>> label = "ROS action aborted"; }
    }

    // ── Deployment ──────────────────────────────────────────────────────
    part def RosContainerImage specializes ContainerImage {
        @MemoIdentity { :>> label = "ROS container image"; }
        attribute rosDistribution : String;
        attribute workspaceOverlay : String;
    }

    part def RosContainerRuntime specializes ContainerRuntime {
        @MemoIdentity { :>> label = "ROS container runtime"; }
        attribute rosDistribution : String;
        attribute rmwImplementation : String;
        attribute rosDomainId : Integer;
    }
}
