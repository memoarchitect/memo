package memo_examples_sysml_diagram_samples_samples_structure_view {
    private import memo::*;
    // Structure sample. Definitions with ports and attributes for the block
    // definition and general views, and a function hierarchy for the
    // functional tree.
    private import ScalarValues::*;


    // ─── Definitions: a kettle and what it is made of ───────────────────

    part def KettleHeater specializes LogicalComponent {
        @MemoIdentity { :>> label = "Heater"; }
        in port powerIn : LogicalPort;
        out port heatOut : LogicalPort;
        attribute :>> responsibility default = "Turns electrical power into heat.";
    }
    // A definition that specializes another: the generalization arrow.
    part def KettleFastHeater specializes KettleHeater {
        @MemoIdentity { :>> label = "Fast heater"; }
        attribute :>> responsibility = "Boils a full kettle in half the time.";
    }
    part def KettleBody specializes LogicalComponent {
        @MemoIdentity { :>> label = "Body"; }
        in port heatIn : LogicalPort;
        attribute :>> responsibility = "Holds the water.";
    }
    part def Kettle specializes LogicalComponent {
        @MemoIdentity { :>> label = "Kettle"; }
        in port mainsIn : LogicalPort;
        attribute :>> responsibility = "Boils water on request.";
        part heater : KettleHeater { @MemoIdentity { :>> label = "Kettle heater"; } }
        part body : KettleBody { @MemoIdentity { :>> label = "Kettle body"; } }
        // More than one of the same part: the multiplicity on the composition.
        part feet[3] : LogicalComponent { @MemoIdentity { :>> label = "Kettle foot"; } }
    }
    part travelKettle : Kettle { @MemoIdentity { :>> label = "Travel kettle"; } }

    // ─── Functions, three levels deep ───────────────────────────────────

    action fnBoilWater : SystemFunction {
        @MemoIdentity { :>> label = "Boil water"; }
        action fnHeatWater : SystemFunction {
            @MemoIdentity { :>> label = "Heat the water"; }
            action fnSwitchHeater : SystemFunction { @MemoIdentity { :>> label = "Switch the heater"; } }
            action fnSenseTemperature : SystemFunction { @MemoIdentity { :>> label = "Sense the temperature"; } }
        }
        action fnProtectKettle : SystemFunction {
            @MemoIdentity { :>> label = "Protect the kettle"; }
            action fnDetectDryBoil : SystemFunction { @MemoIdentity { :>> label = "Detect boiling dry"; } }
        }
        action fnSignalReady : SystemFunction { @MemoIdentity { :>> label = "Signal that the water is ready"; } }
    }
    allocate fnBoilWater to travelKettle;
    allocate fnBoilWater.fnHeatWater to travelKettle.heater;
    allocate fnBoilWater.fnHeatWater.fnSwitchHeater to travelKettle.heater;
    allocate fnBoilWater.fnHeatWater.fnSenseTemperature to travelKettle.body;
    allocate fnBoilWater.fnProtectKettle to travelKettle.heater;
    allocate fnBoilWater.fnProtectKettle.fnDetectDryBoil to travelKettle.body;
    allocate fnBoilWater.fnSignalReady to travelKettle;
}
