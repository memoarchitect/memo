# Realization: complete example

Compile this example alongside the [implementation example](../implementation/recap.md) and its [logical model](../logical/recap.md); its imports refer to those existing packages.


The example identifies the firmware image, execution node, memory and runtime environment. It relates the software to these resources and records an end-to-end path, a physical interface and its carrier.

```sysml
package layer_realization {
    private import memo::*;
    private import layer_logical::*;
    private import layer_implementation::*;

    part firmwareImage : SoftwareDeploymentUnit {
        @MemoIdentity { :>> label = "Firmware image"; }
        attribute :>> unitKind = "Signed firmware image";
        attribute :>> version = "1.0.0";
        attribute :>> integrityProtection = "Signature checked by the bootloader before it runs";
        attribute :>> installationMechanism = "Programmed at the factory; updated over USB";
    }
    allocation : BuildsInto allocate firmware.spo2Item to firmwareImage;
    allocation : BuildsInto allocate firmware.rtosKernel to firmwareImage;

    part mcu : ProcessingNode {
        @MemoIdentity { :>> label = "Main microcontroller"; }
        attribute :>> nodeKind = ProcessingNodeKind::microcontroller;
        attribute :>> processorArchitecture = "Arm Cortex-M4";
        attribute :>> realTimeCapable = true;
        attribute :>> supportsContainerization = false;

        part sram : MemoryDevice {
            @MemoIdentity { :>> label = "Internal SRAM"; }
            attribute :>> memoryKind = "SRAM";
            attribute :>> capacityMB = 0.25 [mega*B];
            attribute :>> nonVolatile = false;
        }
        in port spiIn : PhysicalPort {
            attribute :>> portKind = InterfaceKind::digitalSignal;
            in item samples;
        }
    }
    allocation imageOnMcu : DeploysTo allocate firmwareImage to mcu {
        attribute :>> deploymentKind = DeploymentKind::embedded;
    }

    part mainBoard : HardwareAssembly {
        @MemoIdentity { :>> label = "Main board"; }
        attribute :>> responsibility = "Carry the processor and the analog front end";

        part frontEnd : ElectronicComponent {
            @MemoIdentity { :>> label = "Analog front end"; }
            attribute :>> componentFamily = "Photodiode amplifier and ADC";
            attribute :>> patientContact = false;
            out port spiOut : PhysicalPort {
                attribute :>> portKind = InterfaceKind::digitalSignal;
                out item samples;
            }
        }
        part spiTraces : HardwareComponent {
            @MemoIdentity { :>> label = "SPI traces"; }
            attribute :>> materialSummary = "Copper traces on the board";
            attribute :>> patientContact = false;
        }
    }
    connection : ContainsPart connect mainBoard to mcu;

    part kernelRuntime : RuntimeEnvironment {
        @MemoIdentity { :>> label = "Kernel runtime"; }
        attribute :>> environmentKind = "RTOS";
        attribute :>> osOrRtos = "Real-time kernel 10.6.2";
        attribute :>> providedServices = "Fixed-priority scheduling, timers, message queues";
    }
    allocation : DeployedOn allocate kernelRuntime to mcu;
    allocation : DeployedOn allocate firmware.measurementTask to kernelRuntime;
    allocation : MemoryBinding allocate firmware.measurementTask to mcu.sram {
        attribute :>> bindingKind = "Stack and data";
    }

    part fsSensing : FlowSpecification {
        attribute :>> flowKind = FlowSpecKind::source;
        ref :>> outPort = oximeter.measurement.sensing.signalOut;
    }
    part fsProcessing : FlowSpecification {
        attribute :>> flowKind = FlowSpecKind::path;
        ref :>> inPort = oximeter.measurement.processing.signalIn;
        ref :>> outPort = oximeter.measurement.processing.readingOut;
    }
    part fsDisplay : FlowSpecification {
        attribute :>> flowKind = FlowSpecKind::sink;
        ref :>> inPort = oximeter.display.readingIn;
    }

    part e2eReading : EndToEndFlow {
        @MemoIdentity { :>> label = "Light to displayed reading"; }
        attribute :>> latencyBudgetMs = 1000 [milli*s];
        attribute :>> analysisPurpose = "latency";
        ref :>> logicalSegments = (oximeter.measurement.sensing, oximeter.measurement.processing, oximeter.display);
        ref :>> softwareSegments = firmware.measurementTask;
        ref :>> hostNodes = mcu;
    }
    connection : FlowComprisesSpec connect e2eReading to fsSensing { attribute :>> segmentOrder = 1; }
    connection : FlowComprisesSpec connect e2eReading to fsProcessing { attribute :>> segmentOrder = 2; }
    connection : FlowComprisesSpec connect e2eReading to fsDisplay { attribute :>> segmentOrder = 3; }
    allocation : FlowTraversesBinding allocate e2eReading to firmwareImage;

    interface spiLink : PhysicalInterface connect mainBoard.frontEnd.spiOut to mcu.spiIn {
        @MemoIdentity { :>> label = "Front end to MCU"; }
        attribute :>> signalingKind = SignalingKind::digital;
        attribute :>> mediumKind = PhysicalMediumKind::electrical;
        attribute :>> electricalStandard = "SPI, 3.3 V logic";
        attribute :>> nominalVoltageV = 3.3 [V];
        attribute :>> direction = DirectionKind::output;
    }
    flow : PhysicalTransfer from mainBoard.frontEnd.spiOut.samples to mcu.spiIn.samples {
        attribute :>> quantity = "Digitised photodiode samples";
    }
    allocation : ConnectionBinding allocate spiLink to mainBoard.spiTraces;
}
```

[Return to the layer](../../../ontology/realization.md).
