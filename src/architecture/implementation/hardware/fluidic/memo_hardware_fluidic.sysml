// Fluidic / pneumatic realization subgroup. Fluid- and gas-path parts
// specialize the physical roots in
// memo_architecture_implementation_hardware_common.
package memo_architecture_implementation_hardware_fluidic {
    private import memo_core_stdlib_quantities::*;
    private import ScalarValues::*;
    private import memo_core_elements::MemoIdentity;
    private import memo_architecture_implementation_hardware_common::*;

    part def FluidicComponent specializes PhysicalComponent {
        @MemoIdentity { :>> label = "Fluidic component"; }
        attribute fluidPathRole : String;
        attribute pressureRating : PressureValue[0..1];
    }
    part def PneumaticComponent specializes PhysicalComponent {
        @MemoIdentity { :>> label = "Pneumatic component"; }
        attribute pneumaticRole : String;
    }
}
