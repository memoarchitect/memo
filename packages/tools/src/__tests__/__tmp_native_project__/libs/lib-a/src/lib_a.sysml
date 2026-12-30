
package lib_a {
    private import ScalarValues::*;
    enum def ScopeModeKind { enum allAvailable; enum explicit; }
    part def MethodologyDefinition { attribute id : String; attribute scopeMode : ScopeModeKind; }
    part def ModelMethodBinding {
        attribute id : String;
        attribute modelName : String;
        ref selectedMethodology : MethodologyDefinition;
        attribute scopeMode : ScopeModeKind;
    }
    // The deprecated former spelling, as the ontology keeps it until 0.15.0.
    part def ProjectMethodBinding :> ModelMethodBinding {
        attribute projectName : String;
    }
    part def Widget;
    part chosenMethod : MethodologyDefinition {
        attribute :>> id = "METH-A";
        attribute :>> scopeMode = ScopeModeKind::allAvailable;
    }
}
