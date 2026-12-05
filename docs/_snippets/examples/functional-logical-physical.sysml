action actOcclusionResponse : OperativeAction {
    @MemoIdentity { :>> providedId = "FLP-ACT-001"; :>> label = "Respond to line occlusion"; }
    attribute :>> criticality = CriticalityKind::high;
    perform fnLimitLinePressure;
}

part lcPressureProtection : LogicalComponent {
    @MemoIdentity { :>> providedId = "FLP-LC-001"; :>> label = "Pressure protection element"; }
    attribute :>> controlledVariable = "line pressure";
}

part swPressureSupervisor : SoftwareModule {
    @MemoIdentity { :>> providedId = "FLP-SW-001"; :>> label = "Pressure supervisor"; }
    attribute :>> responsibility = "Pause pumping when measured pressure exceeds threshold.";
    attribute :>> safetyClass = SafetyClassKind::C;
}

part mechReliefValve : MechanicalPart {
    @MemoIdentity { :>> providedId = "FLP-HW-001"; :>> label = "Mechanical relief valve"; }
    attribute :>> mechanicalFunction = "vents line pressure above mechanical set point, independent of software";
    attribute :>> patientContact = false;
}

allocate fnLimitLinePressure to lcPressureProtection;
allocation : RealizedBy allocate lcPressureProtection to swPressureSupervisor;
allocation : RealizedBy allocate lcPressureProtection to mechReliefValve;
connection : Validates connect actOcclusionResponse to valAuthoredActOcclusionResponse;
connection : ProducesEvidence connect vcAuthoredSwPressureSupervisor to evAuthoredVcAuthoredSwPressureSupervisor;
connection : ProducesEvidence connect vcAuthoredFnLimitLinePressure to evAuthoredVcAuthoredFnLimitLinePressure;
satisfy reqAuthoredSwPressureSupervisor by swPressureSupervisor;
connection : DerivesFrom connect needAuthoredSafeOperation to reqAuthoredSwPressureSupervisor;
