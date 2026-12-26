package pose_quality {
    private import memo::*;
    private import memo_middleware_ros::*;

    item def PoseMsg specializes RosMessage {
        attribute theta : ScalarValues::Real;
    }
    item topicPose : PoseMsg;

    // --8<-- [start:publisher]
    part localizer : RosNode, SoftwareProcess {
        out port posePub : RosPublisher {
            ref :>> topic = topicPose;
            attribute :>> offeredQos {
                attribute :>> durability = RosDurabilityKind::volatile;
                attribute :>> deadlineMs = 50 [milli*s];
                attribute :>> livelinessLeaseMs = 200 [milli*s];
                attribute :>> historyDepth = 5;
            }
        }
    }
    // --8<-- [end:publisher]

    // --8<-- [start:subscriber]
    part navigator : RosNode, SoftwareProcess {
        in port poseSub : RosSubscriber {
            ref :>> topic = topicPose;
            attribute :>> requestedQos {
                attribute :>> durability = RosDurabilityKind::volatile;
                attribute :>> deadlineMs = 100 [milli*s];
                attribute :>> livelinessLeaseMs = 300 [milli*s];
                attribute :>> historyDepth = 2;
            }
        }
    }
    interface poseTopic : RosTopicInterface
        connect localizer.posePub to navigator.poseSub;
    // --8<-- [end:subscriber]

    // --8<-- [start:incompatible]
    part recorder : RosNode, SoftwareProcess {
        in port poseSub : RosSubscriber {
            ref :>> topic = topicPose;
            attribute :>> requestedQos {
                attribute :>> durability = RosDurabilityKind::transientLocal;
                attribute :>> deadlineMs = 100 [milli*s];
                attribute :>> livelinessLeaseMs = 300 [milli*s];
                attribute :>> historyDepth = 2;
            }
        }
    }
    interface recording : RosTopicInterface
        connect localizer.posePub to recorder.poseSub;
    // --8<-- [end:incompatible]
}
