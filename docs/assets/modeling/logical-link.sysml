package logical_link {
    private import memo::*;

    // --8<-- [start:types]
    item def CameraImage :> LogicalExchangeItem;

    port def ImagePort :> LogicalPort {
        out item image : CameraImage;
    }
    port def ImageInPort :> LogicalPort::'~LogicalPort' {
        in item image : CameraImage;
    }
    interface def ImageLink :> LogicalInterface {
        end :>> providerPort : ImagePort;
        end :>> consumerPort : ImageInPort;
    }
    // --8<-- [end:types]

    // --8<-- [start:use]
    part camera : LogicalComponent {
        port image : ImagePort;
    }
    part display : LogicalComponent {
        port image : ImageInPort;
    }
    interface liveImage : ImageLink
        connect camera.image to display.image;
    // --8<-- [end:use]
}
