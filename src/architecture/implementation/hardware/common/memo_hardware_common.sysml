// Physical realization taxonomy — shared roots. "Physical" encompasses
// hardware, mechanical, fluidic, pneumatic, optical, acoustic, and thermal
// realization — not only electronics. Assemblies compose components; patient-
// contacting parts must declare contact characteristics (ISO 10993-1;
// rules/crosslayer). Technology-domain subgroups (electrical, mechanical,
// fluidic, optical, sensing) nest in sibling packages and specialize the roots
// declared here; acoustic and thermal parts have no dedicated subgroup and stay
// with the roots.
package memo_architecture_implementation_hardware_common {
    private import memo_core_stdlib_quantities::*;
    private import ScalarValues::*;

    private import memo_core_common::*;
    private import memo_core_enumerations::*;
    private import memo_core_relationships::*;

    // The shared root of the physical family.
    //
    // `PhysicalAssembly` and `PhysicalComponent` each specialized `MemoPart`
    // directly, so the family had two roots and no single type that means
    // "a physical thing". A containment rule has to name one type, and
    // `conformsTo(MemoPart)` is far too wide — it admits a requirement or a
    // hazard. This is that type, and it carries nothing of its own: the split
    // between an assembly and a component is what the two subtypes are for.
    abstract part def PhysicalElement specializes MemoPart {
        @MemoIdentity { :>> label = "Physical element"; } }

    part def PhysicalAssembly specializes PhysicalElement {
        @MemoIdentity { :>> label = "Physical assembly"; }
        attribute responsibility : String;
        attribute safetyRole : String;
        attribute mtbfHours : DurationValue;
        attribute protectionClass : String;
        attribute ipRating : String;
    }
    part def PhysicalSubassembly specializes PhysicalAssembly {
        @MemoIdentity { :>> label = "Physical subassembly"; }
    }
    // Retained name from 0.4; an electronics-centred assembly.
    part def HardwareAssembly specializes PhysicalAssembly {
        @MemoIdentity { :>> label = "Hardware assembly"; }
    }
    // The top of one system's hardware tree, as SoftwareSystem is of its software.
    // The system itself is defined once, in the logical architecture, and is joined
    // to this part by RealizedBy.
    part def HardwareSystem specializes PhysicalAssembly {
        @MemoIdentity { :>> label = "Hardware system"; }
        part subsystem : HardwareSubsystem[0..*];
        part element : PhysicalElement[0..*];
    }

    part def HardwareSubsystem specializes PhysicalAssembly {
        @MemoIdentity { :>> label = "Hardware subsystem"; }
        part subsystem : HardwareSubsystem[0..*];
        part element : PhysicalElement[0..*];
    }

    // How a physical part is fabricated or assembled (IEC/ISO manufacturing transfer).
    enum def ManufacturingProcessKind {
        enum machining;
        enum injectionMolding;
        enum sheetMetal;
        enum additive;
        enum pcbFabrication;
        enum pcbaAssembly;
        enum cableAssembly;
        enum sterilePackaging;
        enum finalAssembly;
        enum other;
    }

    part def PhysicalComponent specializes PhysicalElement {
        @MemoIdentity { :>> label = "Physical component"; }
        attribute materialSummary : String;
        attribute manufacturingProcess : ManufacturingProcessKind[0..1];
        // ISO 10993-1 contact characterization; required when true.
        attribute patientContact : Boolean;
        attribute contactNature : String;
        attribute contactDuration : DurationValue[0..1];
    }

    part def HardwareComponent specializes PhysicalComponent {
        @MemoIdentity { :>> label = "Hardware component"; }
    }

    part def AcousticComponent specializes PhysicalComponent {
        @MemoIdentity { :>> label = "Acoustic component"; }
        attribute acousticFunction : String;
    }
    part def ThermalComponent specializes PhysicalComponent {
        @MemoIdentity { :>> label = "Thermal component"; }
        attribute thermalFunction : String;
        attribute operatingRange : String;
    }
}
