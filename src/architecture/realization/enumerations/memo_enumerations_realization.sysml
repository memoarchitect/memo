package memo_core_enumerations_realization {
    private import ScalarValues::*;

    enum def DeploymentKind {
        enum native;
        enum containerized;
        enum cloudHosted;
        enum embedded;
        enum partitioned;
    }
    enum def ProcessingNodeKind {
        enum CPU;
        enum GPU;
        enum microcontroller;
        enum FPGA;
        enum SoC;
        enum gateway;
        enum cloudServer;
        enum edgeDevice;
        enum DSP;
    }
}
