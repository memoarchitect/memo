part fluidSampleProbe : FluidicComponent {
    @MemoIdentity { :>> providedId = "IVD-HW-001"; :>> label = "Sample probe"; }
    attribute :>> patientContact = false;
    attribute :>> fluidPathRole = "aspirates specimen from primary tube";
    out port pSpecimenOut : PhysicalPort;
}

part fluidReactionCuvette : FluidicComponent {
    @MemoIdentity { :>> providedId = "IVD-HW-002"; :>> label = "Reaction cuvette"; }
    attribute :>> patientContact = false;
    attribute :>> fluidPathRole = "holds specimen-reagent reaction mix";
    in port pSpecimenIn : PhysicalPort;
}

flow exSpecimenFlow : LogicalTransfer from fluidSampleProbe.pSpecimenOut to fluidReactionCuvette.pSpecimenIn {
    @MemoIdentity { :>> providedId = "IVD-EX-001"; :>> label = "Specimen transfer"; }
    attribute :>> contentKind = FlowContentKind::material;
}

item glucoseResult : LogicalExchangeItem {
    @MemoIdentity { :>> providedId = "IVD-IT-001"; }
    attribute :>> contentKind = FlowContentKind::measurement;
    attribute :>> unit = "mg/dL";
    attribute :>> timestampRequired = true;
    attribute :>> codes = loincGlucose;
}

attribute loincGlucose : TerminologyCode {
    attribute :>> systemUri = "http://loinc.org";
    attribute :>> code = "2345-7";
    attribute :>> display = "Glucose [Mass/volume] in Serum or Plasma";
}

connection : Validates connect actRunPanel to valAuthoredActRunPanel;
