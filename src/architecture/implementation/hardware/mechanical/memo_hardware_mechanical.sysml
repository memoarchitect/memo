// Mechanical realization subgroup. Structural and housing parts specialize the
// physical roots in memo_architecture_implementation_hardware_common.
package memo_architecture_implementation_hardware_mechanical {
    private import ScalarValues::*;
    private import memo_core_elements::MemoIdentity;
    private import memo_architecture_implementation_hardware_common::*;

    part def MechanicalPart specializes PhysicalComponent {
        @MemoIdentity { :>> label = "Mechanical part"; }
        attribute mechanicalFunction : String;
    }
    part def Enclosure specializes MechanicalPart {
        @MemoIdentity { :>> label = "Enclosure"; }
        attribute ingressProtection : String;
        attribute cleanability : String;
    }
    // Manufacturing fixture holding or aligning a part during fabrication, assembly or test.
    part def ManufacturingFixture specializes MechanicalPart {
        @MemoIdentity { :>> label = "Manufacturing fixture"; }
        attribute fixturePurpose : String;
    }
    // Production tooling (molds, dies, jigs, crimping dies) used to manufacture parts.
    part def ManufacturingTooling specializes MechanicalPart {
        @MemoIdentity { :>> label = "Manufacturing tooling"; }
        attribute toolingKind : String;
        attribute expectedCycleLife : Integer[0..1];
    }
}
