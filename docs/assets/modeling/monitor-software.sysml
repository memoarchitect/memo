package monitor_software {
    private import memo::*;
    private import ScalarValues::*;

    // --8<-- [start:items]
    item def VitalSample specializes DataItem {
        attribute reading : Real;
    }
    item def AlarmEvent specializes DataItem {
        attribute description : String;
    }
    // --8<-- [end:items]

    part monitoringSoftware : SoftwareSystem {
        // --8<-- [start:acquisition]
        part acquisition : SoftwareProcess {
            attribute :>> addressSpaceIsolated = true;
            part samplerThread : SoftwareThread;
            out port samples : SoftwareDataPort {
                out item sample : VitalSample;
            }
        }
        // --8<-- [end:acquisition]

        part alarmManager : SoftwareProcess {
            // --8<-- [start:threads]
            attribute :>> addressSpaceIsolated = true;
            part evaluatorThread : SoftwareThread;
            part notifierThread : SoftwareThread;
            // --8<-- [end:threads]
            // --8<-- [start:manager-ports]
            in port samples : SoftwareDataPort {
                in item sample : VitalSample;
            }
            out port alarmsOut : SoftwareEventDataPort {
                out item alarm : AlarmEvent;
            }
            // --8<-- [end:manager-ports]
        }

        // --8<-- [start:display]
        part display : SoftwareProcess {
            in port alarmsIn : SoftwareEventDataPort {
                in item alarm : AlarmEvent;
            }
        }
        // --8<-- [end:display]

        // --8<-- [start:sample]
        interface sampleChannel : ComponentExchange
            connect acquisition.samples to alarmManager.samples {
            attribute :>> timingSemantics = "shared memory, latest value";
        }
        flow sampleFlow of VitalSample
            from acquisition.samples.sample to alarmManager.samples.sample;
        // --8<-- [end:sample]

        // --8<-- [start:alarm]
        interface alarmQueue : ComponentExchange
            connect alarmManager.alarmsOut to display.alarmsIn {
            attribute :>> timingSemantics = "POSIX message queue, depth 16";
        }
        flow alarmFlow of AlarmEvent
            from alarmManager.alarmsOut.alarm to display.alarmsIn.alarm;
        // --8<-- [end:alarm]
    }

    // --8<-- [start:system]
    part def ClinicSystems specializes SystemOfSystems;
    part def MonitoringSystem specializes memo_architecture_logical_structure::System;
    part def HospitalRecords specializes memo_architecture_logical_structure::System;
    part def AlarmSubsystem specializes Subsystem;

    part clinic : ClinicSystems {
        part monitoring : MonitoringSystem :> constituentSystem {
            attribute :>> origin = SystemOriginKind::internal;
            part alarms : AlarmSubsystem :> subsystem {
                port alarmFeed : LogicalPort;
            }
            port recordsOut : LogicalPort;
        }
        part records : HospitalRecords :> constituentSystem {
            attribute :>> origin = SystemOriginKind::external;
            port recordsIn : ~LogicalPort;
        }
        interface monitoringToRecords : LogicalInterface
            connect monitoring.recordsOut to records.recordsIn;
    }
    allocation : RealizedBy allocate clinic.monitoring to monitoringSoftware;
    allocation : RealizedBy
        allocate clinic.monitoring.alarms to monitoringSoftware.alarmManager;
    // --8<-- [end:system]

    // --8<-- [start:image]
    part alarmImage : ContainerImage {
        attribute :>> imageReference = "registry.example.com/alarms:1.0.0";
    }
    allocation : BuildsInto allocate monitoringSoftware.acquisition to alarmImage;
    allocation : BuildsInto allocate monitoringSoftware.alarmManager to alarmImage;
    // --8<-- [end:image]

    // --8<-- [start:container]
    part alarmContainer : Container {
        ref :>> image = alarmImage;
    }
    part containerEngine : ContainerRuntime {
        attribute :>> runtimeEngine = "containerd";
    }
    allocation : DeployedOn
        allocate monitoringSoftware.acquisition to alarmContainer;
    allocation : DeployedOn
        allocate monitoringSoftware.alarmManager to alarmContainer;
    allocation : DeployedOn allocate alarmContainer to containerEngine;
    // --8<-- [end:container]

    // --8<-- [start:hardware]
    part monitorBoard : HardwareAssembly;
    part monitorNode : ProcessingNode {
        attribute :>> nodeKind = ProcessingNodeKind::CPU;
    }
    connection : ContainsPart connect monitorBoard to monitorNode;
    part hostOs : OperatingSystem {
        attribute :>> osFamily = "Linux";
        part :>> kernel : OperatingSystemKernel;
    }
    allocation : DeploysTo allocate alarmImage to monitorNode;
    allocation : DeployedOn allocate containerEngine to hostOs;
    allocation : DeployedOn allocate monitoringSoftware.display to hostOs;
    allocation : DeployedOn allocate hostOs to monitorNode;
    // --8<-- [end:hardware]
}

package monitor_review {
    private import memo::*;
    private import monitor_software::*;

    // --8<-- [start:structure]
    view processStructure : MemoBlockDefinitionView {
        expose monitoringSoftware;
        attribute depth = 2;
        ref :>> viewpointDefinition = softwareViewpoint;
    }
    // --8<-- [end:structure]

    // --8<-- [start:connections]
    view processLinks : MemoInternalBlockView {
        expose monitoringSoftware;
        ref :>> subjectElement = monitoringSoftware;
        ref :>> viewpointDefinition = softwareViewpoint;
    }
    // --8<-- [end:connections]

    // --8<-- [start:case]
    requirement alarmDelivery : Requirement {
        doc /* The display shall receive an alarm within 100 ms
               of the alarm manager sending it. */
    }
    verification deliveryTest : VerificationCase {
        subject verified : Base::Anything = alarmDelivery;
        attribute :>> methodKind = MemoVerificationMethodKind::test;
        attribute :>> acceptanceCriteria =
            "Time from alarmsOut to alarmsIn is at most 100 ms.";
    }
    // --8<-- [end:case]

    // The measurements below are fictional examples.
    // --8<-- [start:first-run]
    part releaseOne : ReleaseRecord {
        attribute :>> revision = "1.0.0";
    }
    part firstRun : TestRun {
        ref :>> testedItem = monitoringSoftware.alarmQueue;
        ref :>> testedConfiguration = releaseOne;
        attribute :>> softwareVersion = "1.0.0";
        attribute delay : MeasuredValue {
            :>> criterion = "Alarm delivery delay";
            :>> value = 80 [milli*s];
        }
        attribute :>> measuredValues = (delay);
        attribute :>> verdict = VerificationCases::VerdictKind::pass;
    }
    connection : ProducesEvidence connect deliveryTest to firstRun;
    // --8<-- [end:first-run]

    // --8<-- [start:second-run]
    part releaseTwo : ReleaseRecord {
        attribute :>> revision = "1.1.0";
    }
    part secondRun : TestRun {
        ref :>> testedItem = monitoringSoftware.alarmQueue;
        ref :>> testedConfiguration = releaseTwo;
        attribute :>> softwareVersion = "1.1.0";
        attribute delay : MeasuredValue {
            :>> criterion = "Alarm delivery delay";
            :>> value = 120 [milli*s];
        }
        attribute :>> measuredValues = (delay);
        attribute :>> verdict = VerificationCases::VerdictKind::fail;
    }
    connection : ProducesEvidence connect deliveryTest to secondRun;
    // --8<-- [end:second-run]

    // --8<-- [start:review]
    view deliveryReview : MemoGridView {
        expose deliveryTest;
        expose firstRun;
        expose secondRun;
        part :>> selectionQuery {
            attribute :>> includeElementKinds = ("VerificationCase", "TestRun");
            attribute :>> includeRelationshipKinds = ("ProducesEvidence");
        }
    }
    // --8<-- [end:review]
}
