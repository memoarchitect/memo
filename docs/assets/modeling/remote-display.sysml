package remote_display {
    private import memo::*;

    // --8<-- [start:dispatch]
    part limits : SoftwareModule {
        part checkLimit : SoftwareSubprogram;
    }
    part manager : SoftwareProcess {
        part evaluator : SoftwareThread {
            attribute :>> Dispatch_Protocol =
                AADL_Project::Supported_Dispatch_Protocols::Periodic
                as Thread_Properties::Dispatch_Protocol;
            attribute :>> Period = 20 [milli*s];
            attribute :>> Deadline = 12 [milli*s];
            attribute :>> Execution_Time = 4 [milli*s];
            ref :>> calledSubprograms = (limits.checkLimit);
        }
        out port notify : SoftwareEventPort;
        in port acknowledged : SoftwareEventPort;
    }
    // --8<-- [end:dispatch]

    // --8<-- [start:events]
    part panel : SoftwareProcess {
        in port pending : SoftwareEventPort;
        out port acknowledge : SoftwareEventPort;
    }
    interface notification : ComponentExchange
        connect manager.notify to panel.pending;
    interface acknowledgment : ComponentExchange
        connect panel.acknowledge to manager.acknowledged;
    // --8<-- [end:events]

    // --8<-- [start:bindings]
    part controlCpu : ProcessingNode;
    part panelCpu : ProcessingNode;
    part localRam : MemoryDevice;
    part panelBus : NetworkMedium;
    allocation : DeployedOn allocate manager to controlCpu;
    allocation : DeployedOn allocate panel to panelCpu;
    allocation : MemoryBinding allocate manager to localRam;
    allocation : ConnectionBinding allocate notification to panelBus {
        attribute :>> mediumLatencyMs = 3 [milli*s];
    }
    allocation : ConnectionBinding allocate acknowledgment to panelBus;
    // --8<-- [end:bindings]

    // --8<-- [start:segments]
    part alarmLogic : LogicalComponent {
        out port raised : LogicalPort;
        part origin : FlowSpecification {
            attribute :>> flowKind = FlowSpecKind::source;
            ref :>> outPort = raised;
        }
    }
    part indication : LogicalComponent {
        in port received : ~LogicalPort;
        part destination : FlowSpecification {
            attribute :>> flowKind = FlowSpecKind::sink;
            ref :>> inPort = received;
        }
    }
    interface alarmToIndication : LogicalInterface
        connect alarmLogic.raised to indication.received;
    allocation : RealizedBy allocate alarmLogic to manager;
    allocation : RealizedBy allocate indication to panel;
    // --8<-- [end:segments]

    // --8<-- [start:budget]
    part notificationPath : EndToEndFlow {
        attribute :>> analysisPurpose = "latency";
        attribute :>> latencyBudgetMs = 10 [milli*s];
        ref :>> logicalSegments = (alarmLogic, indication);
        ref :>> softwareSegments = (manager, panel);
        ref :>> hostNodes = (controlCpu, panelCpu);
    }
    connection : FlowComprisesSpec
        connect notificationPath to alarmLogic.origin {
        attribute :>> segmentOrder = 1;
    }
    connection : FlowComprisesSpec
        connect notificationPath to indication.destination {
        attribute :>> segmentOrder = 2;
    }
    // --8<-- [end:budget]
}
