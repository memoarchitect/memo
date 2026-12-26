# Logical: complete example

The example contains the oximeter boundary, measurement subsystem, display and monitoring channel. Ports, interfaces and transfers describe their interactions. The independence relationship records the basis of the channel-separation claim. The state machine of the processing channel says when its function runs.

```sysml
package layer_logical {
    private import memo::*;

    item def PhotoSignal specializes LogicalExchangeItem {
        @MemoIdentity { :>> label = "Photodiode signal"; }
        attribute :>> contentKind = FlowContentKind::measurement;
    }
    item def Spo2Reading specializes LogicalExchangeItem {
        @MemoIdentity { :>> label = "SpO2 reading"; }
        attribute :>> contentKind = FlowContentKind::measurement;
    }

    action fnComputeSpO2 : ComponentFunction {
        @MemoIdentity { :>> label = "Compute SpO2"; }
    }
    allocate fnComputeSpO2 to oximeter.measurement.processing;

    part def OximeterSystem specializes System;
    part oximeter : OximeterSystem {
        @MemoIdentity { :>> label = "Pulse oximeter"; }
        attribute :>> systemBoundaryDescription = "The handheld unit with its finger probe; the charger is outside";
        attribute :>> origin = SystemOriginKind::internal;

        part measurement : Subsystem {
            @MemoIdentity { :>> label = "Measurement"; }
            out port readingOut : LogicalPort { out item spo2 : Spo2Reading; }

            part sensing : LogicalComponent {
                @MemoIdentity { :>> label = "Sensing channel"; }
                attribute :>> componentRole = ComponentRoleKind::channel;
                attribute :>> systemType = SystemTypeKind::hardware;
                attribute :>> responsibility = "Turn the light through the finger into a signal";
                out port signalOut : LogicalPort { out item photoSignal : PhotoSignal; }
            }
            part processing : LogicalComponent {
                @MemoIdentity { :>> label = "Processing channel"; }
                attribute :>> componentRole = ComponentRoleKind::channel;
                attribute :>> systemType = SystemTypeKind::software;
                attribute :>> responsibility = "Compute SpO2 from the signal";
                attribute :>> channelRole = ChannelRoleKind::primary;
                in port signalIn : ~LogicalPort { in item photoSignal : PhotoSignal; }
                out port readingOut : LogicalPort { out item spo2 : Spo2Reading; }

                perform fnComputeSpO2;
                state processingModes : StateMachine {
                    @MemoIdentity { :>> label = "Processing modes"; }
                    state standby : MemoState {
                        attribute :>> stateKind = StateKind::mode;
                    }
                    state measuring : MemoState {
                        attribute :>> stateKind = StateKind::mode;
                        do fnComputeSpO2;
                    }
                    transition tStart first standby then measuring {
                        @TransitionRecord { :>> trigger = "finger detected"; }
                    }
                    transition tStop first measuring then standby {
                        @TransitionRecord { :>> trigger = "finger removed"; }
                    }
                }
            }
            part monitor : LogicalComponent {
                @MemoIdentity { :>> label = "Signal-quality monitor"; }
                attribute :>> componentRole = ComponentRoleKind::channel;
                attribute :>> systemType = SystemTypeKind::software;
                attribute :>> responsibility = "Withhold a reading the raw signal cannot support";
                attribute :>> channelRole = ChannelRoleKind::monitor;
                attribute :>> diversityBasis = "Judges the raw signal against its own threshold, not by the processing algorithm";
                in port signalIn : ~LogicalPort { in item photoSignal : PhotoSignal; }
            }

            interface ceSignal : LogicalInterface connect sensing.signalOut to processing.signalIn {
                @MemoIdentity { :>> label = "Signal to processing"; }
                attribute :>> contentKind = FlowContentKind::measurement;
            }
            flow fxSignal : LogicalTransfer from sensing.signalOut.photoSignal to processing.signalIn.photoSignal;
            bind readingOut = processing.readingOut;

            interface ceSignalToMonitor : LogicalInterface connect sensing.signalOut to monitor.signalIn {
                attribute :>> contentKind = FlowContentKind::measurement;
            }
            flow fxSignalToMonitor : LogicalTransfer from sensing.signalOut.photoSignal to monitor.signalIn.photoSignal;

            connection : IndependentOf connect monitor to processing {
                attribute :>> independenceBasis = "Separate software partition and its own threshold; shares only the sensing channel";
            }
            dependency monitor to processing;
        }
        part display : LogicalComponent {
            @MemoIdentity { :>> label = "Display"; }
            attribute :>> componentRole = ComponentRoleKind::userInterface;
            attribute :>> systemType = SystemTypeKind::logical;
            in port readingIn : ~LogicalPort { in item spo2 : Spo2Reading; }
        }

        interface ceReading : LogicalInterface connect measurement.readingOut to display.readingIn {
            @MemoIdentity { :>> label = "Reading to display"; }
            attribute :>> contentKind = FlowContentKind::measurement;
        }
        flow fxReading : LogicalTransfer from measurement.readingOut.spo2 to display.readingIn.spo2 {
            attribute :>> contentKind = FlowContentKind::measurement;
            attribute :>> latencyRequirement = "Shown within one second of the measurement";
        }
    }
}
```

[Return to the layer](../../../ontology/logical.md).
