package memo_examples_sysml_diagram_samples_samples_containment_view {
    private import memo::*;
    // Containment sample. A container groups components by where they are
    // mounted. The components keep their parent in the structure: grouping is a
    // dependency, not a second composition.
    private import ScalarValues::*;


    part greenhouse : LogicalComponent {
        @MemoIdentity { :>> label = "Greenhouse"; }
        part climateController : LogicalComponent {
            @MemoIdentity { :>> label = "Climate controller"; }
            in port humidityIn : LogicalPort;
            out port fanCommandOut : LogicalPort;
            out port valveCommandOut : LogicalPort;
        }
        part powerUnit : LogicalComponent { @MemoIdentity { :>> label = "Power unit"; } }
        part humiditySensor : LogicalComponent {
            @MemoIdentity { :>> label = "Humidity sensor"; }
            out port humidityOut : LogicalPort;
        }
        part roofFan : LogicalComponent {
            @MemoIdentity { :>> label = "Roof fan"; }
            in port fanCommandIn : LogicalPort;
        }
        part waterValve : LogicalComponent {
            @MemoIdentity { :>> label = "Water valve"; }
            in port valveCommandIn : LogicalPort;
        }
    }

    part controlCabinet : ComponentContainer {
        @MemoIdentity { :>> label = "Control cabinet"; }
        attribute :>> groupingBasis = "Mounted in the cabinet by the door.";
    }
    part growingArea : ComponentContainer {
        @MemoIdentity { :>> label = "Growing area"; }
        attribute :>> groupingBasis = "Mounted among the plants, in the humid zone.";
    }

    #GroupedIn dependency from greenhouse::climateController to controlCabinet;
    #GroupedIn dependency from greenhouse::powerUnit to controlCabinet;
    #GroupedIn dependency from greenhouse::humiditySensor to growingArea;
    #GroupedIn dependency from greenhouse::roofFan to growingArea;
    #GroupedIn dependency from greenhouse::waterValve to growingArea;

    interface humidityLink : ComponentExchange connect greenhouse.humiditySensor.humidityOut to greenhouse.climateController.humidityIn;
    interface fanLink : ComponentExchange connect greenhouse.climateController.fanCommandOut to greenhouse.roofFan.fanCommandIn;
    interface valveLink : ComponentExchange connect greenhouse.climateController.valveCommandOut to greenhouse.waterValve.valveCommandIn;
}
