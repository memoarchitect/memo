// Infusion system internal block diagram.
//
// A dense IBD for trying out IBD editing and routing: an infusion system with
// a pumping module, two delivery manifolds and control electronics, a
// clinician outside it and the patient line it delivers to. Its control, power,
// sensing and clamp wiring is laid so that routing has crossings to resolve.
package memo_examples_infusion_system_ibd {
    private import memo_core_elements::*;
    private import memo_architecture_logical_structure::*;
    private import memo_architecture_implementation_software_interfaces::*;
    part def InfusionSystem specializes System {
        attribute :>> systemBoundaryDescription = "The infusion system: its pumping module, delivery manifolds and control electronics. The clinician and the patient line are outside it.";
    }
    part infusionSystem : InfusionSystem {
        @MemoIdentity { :>> label = "Infusion system"; }
        part pumpingModule : LogicalComponent {
            @MemoIdentity { :>> label = "Pumping module"; }
            part reservoir : LogicalComponent {
                @MemoIdentity { :>> label = "Drug reservoir"; }
                out port drugSupplyOut : LogicalPort;
            }
            part pumpMotor : LogicalComponent {
                @MemoIdentity { :>> label = "Pump motor"; }
                in port drugSupplyIn : LogicalPort;
                out port motorDriveOut : LogicalPort;
                in port motorCommandIn : LogicalPort;
                out port motorStatusOut : LogicalPort;
            }
            part gearbox : LogicalComponent {
                @MemoIdentity { :>> label = "Gearbox"; }
                in port motorDriveIn : LogicalPort;
                out port gearDriveOut : LogicalPort;
                in port gearCommandIn : LogicalPort;
                out port gearStatusOut : LogicalPort;
            }
            part plungerDrive : LogicalComponent {
                @MemoIdentity { :>> label = "Plunger drive"; }
                in port gearDriveIn : LogicalPort;
                out port plungerFlowOut : LogicalPort;
            }
        }
        part primaryManifold : LogicalComponent {
            @MemoIdentity { :>> label = "Primary manifold"; }
            part flowSplitter : LogicalComponent {
                @MemoIdentity { :>> label = "Flow splitter"; }
                in port plungerFlowIn : LogicalPort;
                out port lineAFlowOut : LogicalPort;
                out port lineBFlowOut : LogicalPort;
            }
            part lineA : LogicalComponent {
                @MemoIdentity { :>> label = "Line A tubing"; }
                in port lineAFlowIn : LogicalPort;
                out port channelAFlowOut : LogicalPort;
            }
            part lineB : LogicalComponent {
                @MemoIdentity { :>> label = "Line B tubing"; }
                in port lineBFlowIn : LogicalPort;
                out port channelBFlowOut : LogicalPort;
            }
            part channelA : LogicalComponent {
                @MemoIdentity { :>> label = "Channel A outlet"; }
                in port channelAFlowIn : LogicalPort;
                out port channelASenseOut : LogicalPort;
                in port channelAClampIn : LogicalPort;
                out port channelADeliveryOut : LogicalPort;
            }
            part channelB : LogicalComponent {
                @MemoIdentity { :>> label = "Channel B outlet"; }
                in port channelBFlowIn : LogicalPort;
                out port channelBSenseOut : LogicalPort;
                in port channelBClampIn : LogicalPort;
                out port channelBDeliveryOut : LogicalPort;
            }
        }
        part secondaryManifold : LogicalComponent {
            @MemoIdentity { :>> label = "Secondary manifold"; }
            part valveActuator : LogicalComponent {
                @MemoIdentity { :>> label = "Valve actuator"; }
                out port valveCOut : LogicalPort;
                out port valveDOut : LogicalPort;
                in port valveCommandIn : LogicalPort;
            }
            part channelC : LogicalComponent {
                @MemoIdentity { :>> label = "Channel C outlet"; }
                in port valveCIn : LogicalPort;
                out port channelCSenseOut : LogicalPort;
                in port channelCClampIn : LogicalPort;
                out port channelCDeliveryOut : LogicalPort;
            }
            part channelD : LogicalComponent {
                @MemoIdentity { :>> label = "Channel D outlet"; }
                in port valveDIn : LogicalPort;
                out port channelDSenseOut : LogicalPort;
                in port channelDClampIn : LogicalPort;
                out port channelDDeliveryOut : LogicalPort;
            }
        }
        part controlElectronics : LogicalComponent {
            @MemoIdentity { :>> label = "Control electronics"; }
            part pumpController : LogicalComponent {
                @MemoIdentity { :>> label = "Pump controller"; }
                in port rateDemandIn : LogicalPort;
                out port motorCommandOut : LogicalPort;
                out port gearCommandOut : LogicalPort;
                out port valveCommandOut : LogicalPort;
                out port occlusionCoordinationOut : LogicalPort;
                in port pressureStatusIn : LogicalPort;
                in port occlusionFeedbackIn : LogicalPort;
                in port controllerPowerIn : LogicalPort;
                in port motorStatusIn : LogicalPort;
                in port gearStatusIn : LogicalPort;
            }
            part backupBattery : LogicalComponent {
                @MemoIdentity { :>> label = "Backup battery"; }
                out port batteryPowerOut : LogicalPort;
            }
            part powerDistribution : LogicalComponent {
                @MemoIdentity { :>> label = "Power distribution"; }
                in port batteryPowerIn : LogicalPort;
                out port controllerPowerOut : LogicalPort;
                out port clampPowerOut : LogicalPort;
                out port sensorPowerOut : LogicalPort;
            }
            part occlusionController : LogicalComponent {
                @MemoIdentity { :>> label = "Occlusion controller"; }
                in port stopDemandIn : LogicalPort;
                in port occlusionCoordinationIn : LogicalPort;
                out port occlusionFeedbackOut : LogicalPort;
                in port clampPowerIn : LogicalPort;
                out port channelCClampOut : LogicalPort;
                out port channelDClampOut : LogicalPort;
                out port channelAClampOut : LogicalPort;
                out port channelBClampOut : LogicalPort;
            }
            part pressureSensors : LogicalComponent {
                @MemoIdentity { :>> label = "Pressure sensors"; }
                out port pressureStatusOut : LogicalPort;
                in port sensorPowerIn : LogicalPort;
                in port channelCSenseIn : LogicalPort;
                in port channelDSenseIn : LogicalPort;
                in port channelASenseIn : LogicalPort;
                in port channelBSenseIn : LogicalPort;
            }
        }
    }
    part clinician : LogicalComponent {
        @MemoIdentity { :>> label = "Clinician controls"; }
        out port rateDemandOut : LogicalPort;
        out port stopDemandOut : LogicalPort;
    }
    part patient : LogicalComponent {
        @MemoIdentity { :>> label = "Patient line"; }
        in port channelCDeliveryIn : LogicalPort;
        in port channelDDeliveryIn : LogicalPort;
        in port channelADeliveryIn : LogicalPort;
        in port channelBDeliveryIn : LogicalPort;
    }

    // Native package-level interfaces wire the nested part ports.
    interface drugSupply : ComponentExchange connect infusionSystem.pumpingModule.reservoir.drugSupplyOut to infusionSystem.pumpingModule.pumpMotor.drugSupplyIn;
    interface motorDrive : ComponentExchange connect infusionSystem.pumpingModule.pumpMotor.motorDriveOut to infusionSystem.pumpingModule.gearbox.motorDriveIn;
    interface gearDrive : ComponentExchange connect infusionSystem.pumpingModule.gearbox.gearDriveOut to infusionSystem.pumpingModule.plungerDrive.gearDriveIn;
    interface plungerFlow : ComponentExchange connect infusionSystem.pumpingModule.plungerDrive.plungerFlowOut to infusionSystem.primaryManifold.flowSplitter.plungerFlowIn;
    interface lineAFlow : ComponentExchange connect infusionSystem.primaryManifold.flowSplitter.lineAFlowOut to infusionSystem.primaryManifold.lineA.lineAFlowIn;
    interface lineBFlow : ComponentExchange connect infusionSystem.primaryManifold.flowSplitter.lineBFlowOut to infusionSystem.primaryManifold.lineB.lineBFlowIn;
    interface channelAFlow : ComponentExchange connect infusionSystem.primaryManifold.lineA.channelAFlowOut to infusionSystem.primaryManifold.channelA.channelAFlowIn;
    interface channelBFlow : ComponentExchange connect infusionSystem.primaryManifold.lineB.channelBFlowOut to infusionSystem.primaryManifold.channelB.channelBFlowIn;
    interface valveC : ComponentExchange connect infusionSystem.secondaryManifold.valveActuator.valveCOut to infusionSystem.secondaryManifold.channelC.valveCIn;
    interface valveD : ComponentExchange connect infusionSystem.secondaryManifold.valveActuator.valveDOut to infusionSystem.secondaryManifold.channelD.valveDIn;
    interface rateDemand : ComponentExchange connect clinician.rateDemandOut to infusionSystem.controlElectronics.pumpController.rateDemandIn;
    interface motorCommand : ComponentExchange connect infusionSystem.controlElectronics.pumpController.motorCommandOut to infusionSystem.pumpingModule.pumpMotor.motorCommandIn;
    interface gearCommand : ComponentExchange connect infusionSystem.controlElectronics.pumpController.gearCommandOut to infusionSystem.pumpingModule.gearbox.gearCommandIn;
    interface valveCommand : ComponentExchange connect infusionSystem.controlElectronics.pumpController.valveCommandOut to infusionSystem.secondaryManifold.valveActuator.valveCommandIn;
    interface stopDemand : ComponentExchange connect clinician.stopDemandOut to infusionSystem.controlElectronics.occlusionController.stopDemandIn;
    interface occlusionCoordination : ComponentExchange connect infusionSystem.controlElectronics.pumpController.occlusionCoordinationOut to infusionSystem.controlElectronics.occlusionController.occlusionCoordinationIn;
    interface pressureStatus : ComponentExchange connect infusionSystem.controlElectronics.pressureSensors.pressureStatusOut to infusionSystem.controlElectronics.pumpController.pressureStatusIn;
    interface occlusionFeedback : ComponentExchange connect infusionSystem.controlElectronics.occlusionController.occlusionFeedbackOut to infusionSystem.controlElectronics.pumpController.occlusionFeedbackIn;
    interface batteryPower : ComponentExchange connect infusionSystem.controlElectronics.backupBattery.batteryPowerOut to infusionSystem.controlElectronics.powerDistribution.batteryPowerIn;
    interface controllerPower : ComponentExchange connect infusionSystem.controlElectronics.powerDistribution.controllerPowerOut to infusionSystem.controlElectronics.pumpController.controllerPowerIn;
    interface clampPower : ComponentExchange connect infusionSystem.controlElectronics.powerDistribution.clampPowerOut to infusionSystem.controlElectronics.occlusionController.clampPowerIn;
    interface sensorPower : ComponentExchange connect infusionSystem.controlElectronics.powerDistribution.sensorPowerOut to infusionSystem.controlElectronics.pressureSensors.sensorPowerIn;
    interface motorStatus : ComponentExchange connect infusionSystem.pumpingModule.pumpMotor.motorStatusOut to infusionSystem.controlElectronics.pumpController.motorStatusIn;
    interface gearStatus : ComponentExchange connect infusionSystem.pumpingModule.gearbox.gearStatusOut to infusionSystem.controlElectronics.pumpController.gearStatusIn;
    interface channelCSense : ComponentExchange connect infusionSystem.secondaryManifold.channelC.channelCSenseOut to infusionSystem.controlElectronics.pressureSensors.channelCSenseIn;
    interface channelDSense : ComponentExchange connect infusionSystem.secondaryManifold.channelD.channelDSenseOut to infusionSystem.controlElectronics.pressureSensors.channelDSenseIn;
    interface channelASense : ComponentExchange connect infusionSystem.primaryManifold.channelA.channelASenseOut to infusionSystem.controlElectronics.pressureSensors.channelASenseIn;
    interface channelBSense : ComponentExchange connect infusionSystem.primaryManifold.channelB.channelBSenseOut to infusionSystem.controlElectronics.pressureSensors.channelBSenseIn;
    interface channelCClamp : ComponentExchange connect infusionSystem.controlElectronics.occlusionController.channelCClampOut to infusionSystem.secondaryManifold.channelC.channelCClampIn;
    interface channelDClamp : ComponentExchange connect infusionSystem.controlElectronics.occlusionController.channelDClampOut to infusionSystem.secondaryManifold.channelD.channelDClampIn;
    interface channelAClamp : ComponentExchange connect infusionSystem.controlElectronics.occlusionController.channelAClampOut to infusionSystem.primaryManifold.channelA.channelAClampIn;
    interface channelBClamp : ComponentExchange connect infusionSystem.controlElectronics.occlusionController.channelBClampOut to infusionSystem.primaryManifold.channelB.channelBClampIn;
    interface channelCDelivery : ComponentExchange connect infusionSystem.secondaryManifold.channelC.channelCDeliveryOut to patient.channelCDeliveryIn;
    interface channelDDelivery : ComponentExchange connect infusionSystem.secondaryManifold.channelD.channelDDeliveryOut to patient.channelDDeliveryIn;
    interface channelADelivery : ComponentExchange connect infusionSystem.primaryManifold.channelA.channelADeliveryOut to patient.channelADeliveryIn;
    interface channelBDelivery : ComponentExchange connect infusionSystem.primaryManifold.channelB.channelBDeliveryOut to patient.channelBDeliveryIn;

    // The flow over each interface: what crosses it, end to end.
    flow drugSupplyFlow from infusionSystem.pumpingModule.reservoir.drugSupplyOut to infusionSystem.pumpingModule.pumpMotor.drugSupplyIn;
    flow motorDriveFlow from infusionSystem.pumpingModule.pumpMotor.motorDriveOut to infusionSystem.pumpingModule.gearbox.motorDriveIn;
    flow gearDriveFlow from infusionSystem.pumpingModule.gearbox.gearDriveOut to infusionSystem.pumpingModule.plungerDrive.gearDriveIn;
    flow plungerFlowFlow from infusionSystem.pumpingModule.plungerDrive.plungerFlowOut to infusionSystem.primaryManifold.flowSplitter.plungerFlowIn;
    flow lineAFlowFlow from infusionSystem.primaryManifold.flowSplitter.lineAFlowOut to infusionSystem.primaryManifold.lineA.lineAFlowIn;
    flow lineBFlowFlow from infusionSystem.primaryManifold.flowSplitter.lineBFlowOut to infusionSystem.primaryManifold.lineB.lineBFlowIn;
    flow channelAFlowFlow from infusionSystem.primaryManifold.lineA.channelAFlowOut to infusionSystem.primaryManifold.channelA.channelAFlowIn;
    flow channelBFlowFlow from infusionSystem.primaryManifold.lineB.channelBFlowOut to infusionSystem.primaryManifold.channelB.channelBFlowIn;
    flow valveCFlow from infusionSystem.secondaryManifold.valveActuator.valveCOut to infusionSystem.secondaryManifold.channelC.valveCIn;
    flow valveDFlow from infusionSystem.secondaryManifold.valveActuator.valveDOut to infusionSystem.secondaryManifold.channelD.valveDIn;
    flow rateDemandFlow from clinician.rateDemandOut to infusionSystem.controlElectronics.pumpController.rateDemandIn;
    flow motorCommandFlow from infusionSystem.controlElectronics.pumpController.motorCommandOut to infusionSystem.pumpingModule.pumpMotor.motorCommandIn;
    flow gearCommandFlow from infusionSystem.controlElectronics.pumpController.gearCommandOut to infusionSystem.pumpingModule.gearbox.gearCommandIn;
    flow valveCommandFlow from infusionSystem.controlElectronics.pumpController.valveCommandOut to infusionSystem.secondaryManifold.valveActuator.valveCommandIn;
    flow stopDemandFlow from clinician.stopDemandOut to infusionSystem.controlElectronics.occlusionController.stopDemandIn;
    flow occlusionCoordinationFlow from infusionSystem.controlElectronics.pumpController.occlusionCoordinationOut to infusionSystem.controlElectronics.occlusionController.occlusionCoordinationIn;
    flow pressureStatusFlow from infusionSystem.controlElectronics.pressureSensors.pressureStatusOut to infusionSystem.controlElectronics.pumpController.pressureStatusIn;
    flow occlusionFeedbackFlow from infusionSystem.controlElectronics.occlusionController.occlusionFeedbackOut to infusionSystem.controlElectronics.pumpController.occlusionFeedbackIn;
    flow batteryPowerFlow from infusionSystem.controlElectronics.backupBattery.batteryPowerOut to infusionSystem.controlElectronics.powerDistribution.batteryPowerIn;
    flow controllerPowerFlow from infusionSystem.controlElectronics.powerDistribution.controllerPowerOut to infusionSystem.controlElectronics.pumpController.controllerPowerIn;
    flow clampPowerFlow from infusionSystem.controlElectronics.powerDistribution.clampPowerOut to infusionSystem.controlElectronics.occlusionController.clampPowerIn;
    flow sensorPowerFlow from infusionSystem.controlElectronics.powerDistribution.sensorPowerOut to infusionSystem.controlElectronics.pressureSensors.sensorPowerIn;
    flow motorStatusFlow from infusionSystem.pumpingModule.pumpMotor.motorStatusOut to infusionSystem.controlElectronics.pumpController.motorStatusIn;
    flow gearStatusFlow from infusionSystem.pumpingModule.gearbox.gearStatusOut to infusionSystem.controlElectronics.pumpController.gearStatusIn;
    flow channelCSenseFlow from infusionSystem.secondaryManifold.channelC.channelCSenseOut to infusionSystem.controlElectronics.pressureSensors.channelCSenseIn;
    flow channelDSenseFlow from infusionSystem.secondaryManifold.channelD.channelDSenseOut to infusionSystem.controlElectronics.pressureSensors.channelDSenseIn;
    flow channelASenseFlow from infusionSystem.primaryManifold.channelA.channelASenseOut to infusionSystem.controlElectronics.pressureSensors.channelASenseIn;
    flow channelBSenseFlow from infusionSystem.primaryManifold.channelB.channelBSenseOut to infusionSystem.controlElectronics.pressureSensors.channelBSenseIn;
    flow channelCClampFlow from infusionSystem.controlElectronics.occlusionController.channelCClampOut to infusionSystem.secondaryManifold.channelC.channelCClampIn;
    flow channelDClampFlow from infusionSystem.controlElectronics.occlusionController.channelDClampOut to infusionSystem.secondaryManifold.channelD.channelDClampIn;
    flow channelAClampFlow from infusionSystem.controlElectronics.occlusionController.channelAClampOut to infusionSystem.primaryManifold.channelA.channelAClampIn;
    flow channelBClampFlow from infusionSystem.controlElectronics.occlusionController.channelBClampOut to infusionSystem.primaryManifold.channelB.channelBClampIn;
    flow channelCDeliveryFlow from infusionSystem.secondaryManifold.channelC.channelCDeliveryOut to patient.channelCDeliveryIn;
    flow channelDDeliveryFlow from infusionSystem.secondaryManifold.channelD.channelDDeliveryOut to patient.channelDDeliveryIn;
    flow channelADeliveryFlow from infusionSystem.primaryManifold.channelA.channelADeliveryOut to patient.channelADeliveryIn;
    flow channelBDeliveryFlow from infusionSystem.primaryManifold.channelB.channelBDeliveryOut to patient.channelBDeliveryIn;
}
