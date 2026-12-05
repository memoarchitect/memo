part doseLimitChecker : SoftwareModule {
    @MemoIdentity { :>> providedId = "MDL-SW-001"; }
    attribute :>> responsibility = "Reject therapy parameters outside the drug library's hard limits.";
    attribute :>> safetyClass = SafetyClassKind::C;
    // Axis ownership is this element's package (implementation layer) — not
    // an attribute. Only genuinely orthogonal dimensions remain as tags:
    attribute :>> realizationStage = RealizationStageKind::designed;
    attribute :>> crossCuttingConcerns = (
        CrossCuttingConcernKind::traceability,
        CrossCuttingConcernKind::evidence);
}

part doseLimitCheckerRuntime : SoftwareComponent {
    @MemoIdentity { :>> providedId = "MDL-RT-001"; :>> label = "Dose limit checker task"; }
    attribute :>> periodMs = 50 [milli*s];
    attribute :>> deadlineMs = 50 [milli*s];
    attribute :>> wcetMs = 8 [milli*s];
    attribute :>> memoryBudget = 64 [mega*B];
    attribute :>> schedulingPolicy = SchedulingPolicyKind::fixedPriorityPreemptive;
    attribute :>> realizationStage = RealizationStageKind::deployed;
}

verification vcLimitEnforcement : VerificationCase {
    @MemoIdentity { :>> providedId = "MDL-VC-001"; :>> label = "Verify hard limit enforcement"; }
    attribute :>> methodKind = MemoVerificationMethodKind::test;
    attribute :>> acceptanceCriteria = "all out-of-limit programs rejected across the equivalence classes";

    subject verified : Base::Anything[*] = (doseLimitChecker);
}

part evAuthoredVcLimitEnforcement : MemoEvidence {
    attribute :>> evidenceKind = EvidenceKind::evidence;
    @MemoIdentity { :>> providedId = "ML-EV-A01"; :>> label = "Verify hard limit enforcement report"; }
    attribute :>> evidenceType = "test report";
    attribute :>> resultSummary = "Illustrative result: the acceptance criteria are met.";
}

#refinement dependency doseLimitCheckerRuntime to doseLimitChecker;
connection : ProducesEvidence connect vcLimitEnforcement to evAuthoredVcLimitEnforcement;
satisfy reqAuthoredDoseLimitChecker by doseLimitChecker;
connection : DerivesFrom connect needAuthoredSafeOperation to reqAuthoredDoseLimitChecker;
