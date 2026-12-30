package memo_core_enumerations_logical {
    private import ScalarValues::*;

    // Which parts a nested system view keeps. Hardware and software open on what
    // realizes the part. A view that states none keeps all three.
    enum def NestedStructureKind {
        // `LogicalComponent` and its specializations.
        enum logical;
        // `PhysicalElement` and its specializations.
        enum hardware;
        // `SoftwareElement` and its specializations.
        enum software;
    }
}
