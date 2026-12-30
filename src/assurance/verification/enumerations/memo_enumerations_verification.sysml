package memo_core_enumerations_verification {
    private import ScalarValues::*;

    // How much of the product a test exercises, and where it is carried out: the protocol of a
    // verification case (FDA's recommended performance-testing information), not a record of a run.
    enum def TestLevelKind {
        enum unit;
        enum integration;
        enum subassembly;
        enum system;
        enum systemWithAccessories;
    }
    enum def TestCategoryKind {
        enum software;
        enum hardware;
        enum firmware;
        enum system;
        enum systemOfSystems;
        enum mechanical;
        enum electrical;
        enum cybersecurity;
        enum usability;
        enum performance;
        enum reliability;
        enum regulatoryCompliance;
        enum other;
    }
    enum def TestEnvironmentKind {
        enum bench;
        enum inSilico;
        enum exVivo;
        enum cadaver;
        enum animal;
        enum clinical;
    }
    enum def ValidationMethodKind {
        enum clinicalTrial;
        enum summativeUsabilityTest;
        enum comparativeStudy;
        enum benchmarkTest;
        enum simulatedUse;
    }
}
