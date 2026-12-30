package memo_assurance_quality_gates {
    private import ScalarValues::*;

    private import memo_core_elements::*;
    private import memo_core_enumerations_core::*;

    part def QualityGate :> MemoPart {
        @MemoIdentity { :>> label = "Quality gate"; }
        attribute gateStage : WorkflowStageKind;
        attribute passCriteria : String;
    }

    part gateLightComplete : QualityGate {
        @MemoIdentity { :>> providedId = "GATE-001"; :>> label = "LightMethodReady"; }
        attribute :>> gateStage = WorkflowStageKind::verificationStage;
        attribute :>> passCriteria = "Core traceability, risk, verification, and RMF view support are present.";
    }
}
