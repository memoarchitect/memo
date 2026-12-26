package robot_requests {
    private import memo::*;
    private import memo_middleware_ros::*;
    private import ScalarValues::*;

    // --8<-- [start:lookup]
    item def StationRequest specializes RosServiceRequest {
        attribute stationId : String;
    }
    item def StationResponse specializes RosServiceResponse {
        attribute available : Boolean;
    }

    part def Dispatcher specializes RosNode, SoftwareProcess {
        inout port lookup : RosServiceClient {
            attribute :>> serviceName = "/station_available";
            out item :>> request : StationRequest;
            in item :>> response : StationResponse;
        }
    }
    part dispatcher : DeliveryDispatcher;
    part directory : RosNode, SoftwareProcess {
        inout port check : RosServiceServer {
            attribute :>> serviceName = "/station_available";
            in item :>> request : StationRequest;
            out item :>> response : StationResponse;
        }
    }
    interface stationLookup : RosServiceInterface
        connect dispatcher.lookup to directory.check {
        attribute :>> direction = DirectionKind::inputOutput;
    }
    // --8<-- [end:lookup]

    // --8<-- [start:payloads]
    item def TravelGoal specializes RosActionGoal {
        attribute stationId : String;
    }
    item def TravelAcceptance specializes RosActionAcceptance {
        attribute accepted : Boolean;
    }
    item def TravelFeedback specializes RosActionFeedback {
        attribute remainingMeters : Real;
    }
    item def TravelResult specializes RosActionResult {
        attribute reached : Boolean;
    }
    item def TravelCancel specializes RosActionCancel;
    item def TravelStatus specializes RosActionStatus;
    // --8<-- [end:payloads]

    // --8<-- [start:travel]
    part def DeliveryDispatcher specializes Dispatcher {
        inout port travel : RosActionClient {
            attribute :>> actionName = "/drive_to_station";
            out item :>> goal : TravelGoal;
            in item :>> acceptance : TravelAcceptance;
            in item :>> feedback : TravelFeedback;
            in item :>> result : TravelResult;
            out item :>> cancel : TravelCancel;
            in item :>> actionStatus : TravelStatus;
        }
    }
    part navigator : RosNode, SoftwareProcess {
        inout port drive : RosActionServer {
            attribute :>> actionName = "/drive_to_station";
            in item :>> goal : TravelGoal;
            out item :>> acceptance : TravelAcceptance;
            out item :>> feedback : TravelFeedback;
            out item :>> result : TravelResult;
            in item :>> cancel : TravelCancel;
            out item :>> actionStatus : TravelStatus;
        }
    }
    interface driveToStation : RosActionInterface
        connect dispatcher.travel to navigator.drive {
        attribute :>> direction = DirectionKind::inputOutput;
    }
    // --8<-- [end:travel]
}
