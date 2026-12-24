package memo_examples_sysml_diagram_samples_samples_connector_view {
    private import memo::*;
    // Connector sample. One charging station with every kind of port and every
    // kind of line an internal block diagram draws. The views over it differ
    // only in what they choose to show.
    private import ScalarValues::*;
    private import memo_viewpoints_rendering::*;
    private import memo_viewpoints_definitions_layout::MemoLayoutLineStyle;


    // What the lines carry. The colour of a flow follows what moves.
    item def ChargeCurrent specializes InterfaceItem { attribute :>> itemKind = InterfaceItemKind::energy; }
    item def CoolantFluid specializes InterfaceItem { attribute :>> itemKind = InterfaceItemKind::fluid; }
    item def ControlCommand specializes InterfaceItem { attribute :>> itemKind = InterfaceItemKind::command; }
    item def MeterReading specializes InterfaceItem { attribute :>> itemKind = InterfaceItemKind::data; }

    // An interface with a name of its own, so its type is written on the line.
    interface def ChargePlugInterface specializes LogicalInterface {
        @MemoIdentity { :>> label = "Charge plug"; }
    }

    // ─── Styles a part or a connector can point at ──────────────────────

    part powerStyle : ColorStyle {
        attribute :>> fillColor = "#FFF4E5";
        attribute :>> borderColor = "#C2410C";
        attribute :>> lineColor = "#C2410C";
        attribute :>> textColor = "#7C2D12";
        attribute :>> lineStyle = MemoLayoutLineStyle::solid;
    }
    part serviceStyle : ColorStyle {
        attribute :>> fillColor = "#EEF2FF";
        attribute :>> borderColor = "#4338CA";
        attribute :>> lineColor = "#4338CA";
        attribute :>> textColor = "#312E81";
        attribute :>> lineStyle = MemoLayoutLineStyle::dashed;
    }

    // ─── The station ────────────────────────────────────────────────────

    part chargingStation : LogicalComponent {
        @MemoIdentity { :>> label = "Charging station"; }
        in port gridIn : LogicalPort { in item current : ChargeCurrent; }
        // A port with ports inside it: one plug, three contacts, each with its
        // own direction.
        inout port plug : LogicalPort {
            out port plugPower : LogicalPort { out item current : ChargeCurrent; }
            in port plugSense : LogicalPort { in item reading : MeterReading; }
            inout port plugData : LogicalPort { inout item command : ControlCommand; }
        }
        inout port servicePort : LogicalPort { inout item command : ControlCommand; }

        part converter : LogicalComponent {
            @MemoIdentity { :>> label = "Power converter"; }
            attribute :>> componentRole = ComponentRoleKind::generic;
            @MemoStyle { :>> style = powerStyle; }
            in port acIn : LogicalPort { in item current : ChargeCurrent; }
            out port dcOut : LogicalPort { out item current : ChargeCurrent; }
            in port coolantIn : LogicalPort { in item coolant : CoolantFluid; }
            out port coolantOut : LogicalPort { out item coolant : CoolantFluid; }
            in port setpointIn : LogicalPort { in item command : ControlCommand; }
            out port voltageOut : LogicalPort { out item reading : MeterReading; }
            out port currentOut : LogicalPort { out item reading : MeterReading; }
            out port temperatureOut : LogicalPort { out item reading : MeterReading; }
        }
        part cooler : LogicalComponent {
            @MemoIdentity { :>> label = "Coolant loop"; }
            attribute :>> componentRole = ComponentRoleKind::generic;
            out port coldOut : LogicalPort { out item coolant : CoolantFluid; }
            in port warmIn : LogicalPort { in item coolant : CoolantFluid; }
        }
        part controller : LogicalComponent {
            @MemoIdentity { :>> label = "Station controller"; }
            attribute :>> componentRole = ComponentRoleKind::controlElement;
            @MemoStyle {
                :>> style = serviceStyle;
                :>> image = "data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24'%3E%3Crect x='5' y='5' width='14' height='14' rx='2' fill='%234338CA'/%3E%3Cpath d='M9 2v3M15 2v3M9 19v3M15 19v3M2 9h3M2 15h3M19 9h3M19 15h3' stroke='%234338CA' stroke-width='2'/%3E%3C/svg%3E";
                :>> imagePlacement = ImagePlacementKind::icon;
            }
            out port setpointOut : LogicalPort { out item command : ControlCommand; }
            in port voltageIn : LogicalPort { in item reading : MeterReading; }
            in port currentIn : LogicalPort { in item reading : MeterReading; }
            in port temperatureIn : LogicalPort { in item reading : MeterReading; }
            inout port serviceLink : LogicalPort { inout item command : ControlCommand; }
        }
        // Connected to the controller part to part, with no port at either end.
        part statusLamp : LogicalComponent {
            @MemoIdentity { :>> label = "Status lamp"; }
            attribute :>> componentRole = ComponentRoleKind::userInterface;
        }
        // Connected to nothing: it still has a place on the drawing.
        part nameplate : LogicalComponent { @MemoIdentity { :>> label = "Nameplate"; } }

        connection lampWiring connect controller to statusLamp;
    }
    part vehicle : LogicalComponent {
        @MemoIdentity { :>> label = "Vehicle"; }
        inout port inlet : LogicalPort {
            in port inletPower : LogicalPort { in item current : ChargeCurrent; }
        }
    }
    part gridSupply : LogicalComponent {
        @MemoIdentity { :>> label = "Grid supply"; }
        out port feed : LogicalPort { out item current : ChargeCurrent; }
    }

    // ─── The lines ──────────────────────────────────────────────────────

    // Energy.
    flow gridPower of ChargeCurrent from gridSupply.feed.current to chargingStation.gridIn.current;
    // Material, round a loop: out one side and back in the other.
    flow coldCoolant of CoolantFluid from chargingStation.cooler.coldOut.coolant to chargingStation.converter.coolantIn.coolant;
    flow warmCoolant of CoolantFluid from chargingStation.converter.coolantOut.coolant to chargingStation.cooler.warmIn.coolant;
    // Control.
    flow powerSetpoint of ControlCommand from chargingStation.controller.setpointOut.command to chargingStation.converter.setpointIn.command;
    // Three readings between the same two parts: the summary draws one line
    // with a count, everything draws all three.
    flow voltageReading of MeterReading from chargingStation.converter.voltageOut.reading to chargingStation.controller.voltageIn.reading;
    flow currentReading of MeterReading from chargingStation.converter.currentOut.reading to chargingStation.controller.currentIn.reading;
    flow temperatureReading of MeterReading from chargingStation.converter.temperatureOut.reading to chargingStation.controller.temperatureIn.reading;
    // Delegation from the station's boundary to the part behind it.
    bind chargingStation.gridIn = chargingStation.converter.acIn;
    bind chargingStation.converter.dcOut = chargingStation.plug.plugPower;
    bind chargingStation.servicePort = chargingStation.controller.serviceLink;
    // A typed interface between two boundaries.
    interface plugToVehicle : ChargePlugInterface connect chargingStation.plug to vehicle.inlet {
        attribute :>> interfaceKind = InterfaceKind::power;
        attribute :>> direction = DirectionKind::inputOutput;
        attribute :>> protocol = "Pilot signal";
    }

    // ─── Legends ────────────────────────────────────────────────────────

    // Colours parts by an attribute they carry.
    part roleLegend : MemoLegend {
        attribute :>> attributeName = "componentRole";
        attribute :>> appliesTo = LegendScopeKind::parts;
        part powerSwatch : MemoLegendSwatch :> swatches { attribute :>> value = "generic"; attribute :>> label = "Carries power"; attribute :>> color = "#C2410C"; }
        part controlSwatch : MemoLegendSwatch :> swatches { attribute :>> value = "controlElement"; attribute :>> label = "Controls"; attribute :>> color = "#4338CA"; }
        part lampSwatch : MemoLegendSwatch :> swatches { attribute :>> value = "userInterface"; attribute :>> label = "Shows state"; attribute :>> color = "#0F766E"; }
    }
    // Colours connectors by the type of the connection.
    part connectorLegend : MemoLegend {
        attribute :>> derivedFrom = LegendSourceKind::elementKind;
        attribute :>> appliesTo = LegendScopeKind::connections;
        part flowSwatch : MemoLegendSwatch :> swatches { attribute :>> value = "flow"; attribute :>> label = "Something moves"; attribute :>> color = "#0F766E"; attribute :>> description = "A flow of energy, material, data or commands."; attribute :>> lineStyle = "solid"; }
        part bindSwatch : MemoLegendSwatch :> swatches { attribute :>> value = "bind"; attribute :>> label = "The same port"; attribute :>> color = "#64748B"; attribute :>> description = "A boundary port and the port behind it."; attribute :>> lineStyle = "dashed"; }
        part plugSwatch : MemoLegendSwatch :> swatches { attribute :>> value = "ChargePlugInterface"; attribute :>> label = "Charge plug"; attribute :>> color = "#B91C1C"; attribute :>> lineStyle = "dotted"; }
    }
}
