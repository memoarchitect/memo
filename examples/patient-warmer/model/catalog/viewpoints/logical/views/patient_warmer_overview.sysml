package memo_examples_patient_warmer_viewpoints_logical_views_patient_warmer_overview {
    private import memo::*;
    private import memo_examples_patient_warmer::*;

    view patientWarmerOverview : MemoInternalBlockView {
        expose memo_examples_patient_warmer::*;
        attribute depth = 3;
        ref :>> subjectElement = patientWarmer; ref :>> viewpointDefinition = logicalArchitectureViewpoint;
    }
}
