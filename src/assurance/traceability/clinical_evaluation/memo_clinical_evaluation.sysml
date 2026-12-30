package memo_assurance_verification_validation_clinical_evaluation {
    private import ScalarValues::*;

    private import memo_core_elements::*;

    part def ClinicalEvaluation :> MemoPart {
        @MemoIdentity { :>> label = "Clinical evaluation"; }
        attribute evaluationStage : String;
        attribute clinicalDataSource : String;
        attribute conclusion : String;
    }
}
