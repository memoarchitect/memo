package memo_examples_sysml_diagram_samples_samples_nested_system_view {
    private import memo::*;
    // Nested system sample. One system with logical parts two levels deep, and
    // the hardware and software that realize it. Hardware and software are not
    // written inside a logical part: `RealizedBy` leads from one to the other.
    private import ScalarValues::*;


    part kiln : System {
        @MemoIdentity { :>> label = "Pottery kiln"; }
        part firingControl : LogicalComponent {
            @MemoIdentity { :>> label = "Firing control"; }
            in port temperatureIn : LogicalPort;
            out port heatCommandOut : LogicalPort;
            part schedule : LogicalComponent {
                @MemoIdentity { :>> label = "Firing schedule"; }
                out port targetOut : LogicalPort;
            }
            part regulator : LogicalComponent {
                @MemoIdentity { :>> label = "Temperature regulator"; }
                in port targetIn : LogicalPort;
            }
        }
        part chamber : LogicalComponent {
            @MemoIdentity { :>> label = "Firing chamber"; }
            in port heatCommandIn : LogicalPort;
            out port temperatureOut : LogicalPort;
        }
    }

    part kilnHardware : HardwareSystem {
        @MemoIdentity { :>> label = "Kiln hardware"; }
        part controlBox : HardwareSubsystem {
            @MemoIdentity { :>> label = "Control box"; }
            part relay : PhysicalComponent { @MemoIdentity { :>> label = "Heater relay"; } }
            part thermocouple : PhysicalComponent { @MemoIdentity { :>> label = "Thermocouple"; } }
        }
        part heater : PhysicalComponent { @MemoIdentity { :>> label = "Heating coil"; } }
    }

    part kilnSoftware : SoftwareSystem {
        @MemoIdentity { :>> label = "Kiln software"; }
        part controlLoop : SoftwareModule { @MemoIdentity { :>> label = "Control loop"; } }
        part scheduleStore : SoftwareModule { @MemoIdentity { :>> label = "Schedule store"; } }
    }

    allocation hardwareLink : RealizedBy allocate kiln to kilnHardware;
    allocation softwareLink : RealizedBy allocate kiln to kilnSoftware;

    interface temperatureLink : ComponentExchange connect kiln.chamber.temperatureOut to kiln.firingControl.temperatureIn;
    interface heatLink : ComponentExchange connect kiln.firingControl.heatCommandOut to kiln.chamber.heatCommandIn;
    interface targetLink : ComponentExchange connect kiln.firingControl.schedule.targetOut to kiln.firingControl.regulator.targetIn;
}
