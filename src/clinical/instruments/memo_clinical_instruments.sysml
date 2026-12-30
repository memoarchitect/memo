// Clinical instruments. An instrument is a passive thing a step uses: a person or a system performs the
// step, and the step names the instrument in `instruments` (the `Uses` relation).
//
// Instruments form families by native specialization. The families here are common to many fields; a
// project declares the subtypes its own field needs, as deep as it needs them, and they are offered
// wherever an instrument is:
//
//   part def AblationCatheter specializes ClinicalCatheter;
//   part def IrrigatedAblationCatheter specializes AblationCatheter;
//   part ablationCatheter : AblationCatheter;
//
//   action ablate : ClinicalStep { ref :>> instruments = (ablationCatheter, sheath); }
//
// A clinical step uses a generic type and names no product. A product that is such an instrument says so
// where it is defined, by specializing the type as well: `part def OurCatheter specializes System,
// AblationCatheter`. An operational step can then use the product itself.
//
// Cost, quantity and reprocessing time are on every `WorkflowResource`, and the device nomenclature code
// is in `codes`.
package memo_extension_clinical_instruments {
    private import ScalarValues::*;

    private import memo_architecture_operational_workflows::*;
    private import memo_core_elements::*;
    private import memo_viewpoints_rendering_diagrams::*;

    part def ClinicalInstrument specializes WorkflowResource {
        @MemoIdentity { :>> label = "Clinical instrument"; }
        // A project says `consumable` for one that is used up.
        attribute :>> resourceKind default ResourceKind::instrument;
    }

    // A tube placed in a vessel, duct or cavity.
    part def ClinicalCatheter specializes ClinicalInstrument {
        @MemoIdentity { :>> label = "Catheter"; }
    }

    // An instrument that joins or closes tissue with staples, held by hand or by a robot.
    part def ClinicalStapler specializes ClinicalInstrument {
        @MemoIdentity { :>> label = "Stapler"; }
    }

    part explorerInstrumentsClassification : ExplorerClassification {
        @MemoIdentity { :>> providedId = "EXPL-032"; :>> label = "instrumentsExplorerClassification"; }
        attribute :>> sourceNamespace = "instruments";
        attribute :>> explorerDomain = "architecture";
        attribute :>> explorerGroup = "operational";
    }
}
