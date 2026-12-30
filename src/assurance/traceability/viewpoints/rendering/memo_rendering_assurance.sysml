package memo_viewpoints_rendering_assurance {
    private import ScalarValues::*;
    private import memo_core_elements::*;
    private import memo_viewpoints_definitions_layout::MemoLayoutLineStyle;
    private import memo_viewpoints_rendering_diagrams::*;

    part kindClinicalEvaluationRendering : KindRendering { :>> kindName = "ClinicalEvaluation"; :>> kindColor = "#D47B0C"; }
}
