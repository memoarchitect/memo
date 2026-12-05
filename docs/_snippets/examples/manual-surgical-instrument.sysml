part needleHolder : PhysicalAssembly {
    @MemoIdentity { :>> providedId = "MSI-DEV-001"; }
    attribute :>> responsibility = "grasp and drive a suture needle";
}

part jawAssembly : MechanicalPart {
    @MemoIdentity { :>> providedId = "MSI-PART-001"; :>> label = "Tungsten carbide jaws"; }
    attribute :>> mechanicalFunction = "serrated needle grip";
    attribute :>> patientContact = true;
    attribute :>> contactNature = "intact tissue / surgical site, indirect";
    attribute :>> contactDuration = "limited (<24 h)";
}

part ratchetLock : MechanicalPart {
    @MemoIdentity { :>> providedId = "MSI-PART-002"; }
    attribute :>> mechanicalFunction = "maintains jaw clamping force without continuous grip";
    attribute :>> patientContact = false;
}

#refinement dependency needleHolder to jawAssembly;
#refinement dependency needleHolder to ratchetLock;
