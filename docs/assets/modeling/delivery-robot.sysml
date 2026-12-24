package delivery_robot {
    private import memo::*;
    private import ScalarValues::*;
    private import memo_middleware_ros::*;

    // --8<-- [start:data]
    item def Pose specializes DataItem {
        attribute x : Real;
        attribute y : Real;
        attribute heading : Real;
    }
    item def SmoothedPose specializes Pose;
    item def BatteryLevel specializes DataItem { attribute chargePercent : Real; }
    item def RobotState specializes DataItem {
        item pose : Pose;
        item battery : BatteryLevel;
        attribute measuredNs : Integer;
    }
    item def VelocityCommand specializes DataItem {
        attribute linear : Real;
        attribute angular : Real;
    }
    // --8<-- [end:data]

    // --8<-- [start:functions]
    action def EstimateState :> ComponentFunction { out item robotState : RobotState; }
    action def SmoothPose :> ComponentFunction {
        in item raw : Pose;
        out item smoothed : SmoothedPose;
    }
    action def PlanMotion :> ComponentFunction {
        in item pose : SmoothedPose;
        out item command : VelocityCommand;
    }
    action def WatchBattery :> ComponentFunction { in item battery : BatteryLevel; }

    action def RecordState :> ComponentFunction { in item reading : RobotState; }

    part def DeliveryRobot specializes memo_architecture_logical_structure::System;
    part robot : DeliveryRobot;
    action driveRobot : SystemFunction {
        action estimate : EstimateState;
        action smooth : SmoothPose;
        action plan : PlanMotion;
        action watch : WatchBattery;
        action logState : RecordState;
    }
    #FunctionalRoot dependency from robot to driveRobot;
    // --8<-- [end:functions]

    // --8<-- [start:flows]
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
    action recordSnapshot : FunctionalFlow {
        action estimate :> driveRobot.estimate;
        action logState :> driveRobot.logState;
        first estimate then logState;
    }
    // --8<-- [end:flows]

    // --8<-- [start:full]
    item def StateMsg specializes RosMessage {
        attribute :>> rosTypeName = "example_msgs/msg/StateSnapshot";
        attribute px : Real;
        attribute py : Real;
        attribute theta : Real;
        attribute chargePercent : Real;
        attribute stampNs : Integer;
    }
    item topicState : StateMsg;

    occurrence def StateInStateMsg :> DataMapping {
        item :>> data : RobotState;
        item :>> wire : StateMsg;
        bind data.pose.x = wire.px;
        bind data.pose.y = wire.py;
        bind data.pose.heading = wire.theta;
        bind data.battery.chargePercent = wire.chargePercent;
        bind data.measuredNs = wire.stampNs;
    }
    // --8<-- [end:full]

    // --8<-- [start:split]
    item def PoseMsg specializes RosMessage {
        attribute :>> rosTypeName = "example_msgs/msg/Pose2D";
        attribute px : Real; attribute py : Real; attribute theta : Real;
    }
    item def BatteryMsg specializes RosMessage {
        attribute :>> rosTypeName = "example_msgs/msg/ChargePercent";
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
    // --8<-- [end:split]

    // --8<-- [start:nodes]
    part robotSoftware : SoftwareSystem {
        part localizer : RosNode, SoftwareProcess {
            attribute :>> nodeNamespace = "/robot/localization";
            // --8<-- [start:workers]
            part estimationThread : SoftwareThread;
            part smoothingThread : SoftwareThread;
            // --8<-- [end:workers]
            out port statePub : RosPublisher { ref :>> topic = topicState; }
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
        part recorder : RosNode, SoftwareProcess {
            attribute :>> nodeNamespace = "/robot/recording";
            in port stateSub : RosSubscriber { ref :>> topic = topicState; }
        }
        interface stateTopic : RosTopicInterface connect localizer.statePub to recorder.stateSub;
        interface poseTopic : RosTopicInterface connect localizer.posePub to navigator.poseSub;
        interface batteryTopic : RosTopicInterface connect localizer.batteryPub to supervisor.batterySub;
    }
    // --8<-- [end:nodes]

    // --8<-- [start:allocation]
    allocate driveRobot.estimate to robotSoftware.localizer;
    allocate driveRobot.smooth to robotSoftware.localizer;
    allocate driveRobot.plan to robotSoftware.navigator;
    allocate driveRobot.watch to robotSoftware.supervisor;
    allocate driveRobot.logState to robotSoftware.recorder;
    // --8<-- [end:allocation]

    // --8<-- [start:images]
    part sensingImage : RosContainerImage;
    part navigationImage : RosContainerImage;
    allocation : BuildsInto allocate robotSoftware.localizer to sensingImage;
    allocation : BuildsInto allocate robotSoftware.navigator to navigationImage;
    part sensingContainer : Container {
        ref :>> image = sensingImage;
    }
    part navigationContainer : Container {
        ref :>> image = navigationImage;
    }
    allocation : DeployedOn allocate robotSoftware.localizer to sensingContainer;
    allocation : DeployedOn allocate robotSoftware.navigator to navigationContainer;
    // --8<-- [end:images]

    // --8<-- [start:platform]
    part robotRuntime : RosContainerRuntime {
        attribute :>> rosDomainId = 7;
    }
    part robotOs : OperatingSystem {
        attribute :>> osFamily = "Linux";
    }
    part controlBoard : HardwareAssembly;
    part robotCpu : ProcessingNode {
        attribute :>> nodeKind = ProcessingNodeKind::CPU;
    }
    connection : ContainsPart connect controlBoard to robotCpu;
    allocation : DeploysTo allocate sensingImage to robotCpu;
    allocation : DeploysTo allocate navigationImage to robotCpu;
    allocation : DeployedOn allocate sensingContainer to robotRuntime;
    allocation : DeployedOn allocate navigationContainer to robotRuntime;
    allocation : DeployedOn allocate robotRuntime to robotOs;
    allocation : DeployedOn allocate robotSoftware.recorder to robotOs;
    allocation : DeployedOn allocate robotSoftware.supervisor to robotOs;
    allocation : DeployedOn allocate robotOs to robotCpu;
    // --8<-- [end:platform]
}
