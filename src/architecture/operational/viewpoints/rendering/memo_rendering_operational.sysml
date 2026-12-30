package memo_viewpoints_rendering_operational {
    private import ScalarValues::*;
    private import memo_core_elements::*;
    private import memo_viewpoints_definitions_layout::MemoLayoutLineStyle;
    private import memo_viewpoints_rendering_diagrams::*;

    part layerOperationalRendering : LayerRendering {
        @MemoIdentity { :>> providedId = "LAYER-OPERATIONAL"; :>> label = "OperationalLayerRendering"; }
        attribute :>> layerId = "operational";
        attribute :>> layerLabel = "Operational";
        attribute :>> layerColor = "#0D54A8";
    }

    // ── Kind colours: one hue per layer, with slight variations between its kinds ─────────
    // Operational: who and where, the clinical level and capabilities, then the operational level and features
    part kindOperationalParticipantRendering : KindRendering { :>> kindName = "OperationalParticipant"; :>> kindColor = "#1565C0"; }
    part kindOperationalEntityRendering : KindRendering { :>> kindName = "OperationalEntity"; :>> kindColor = "#1565C0"; }
    part kindUseContextRendering : KindRendering { :>> kindName = "UseContext"; :>> kindColor = "#1565C0"; }
    part kindUseEnvironmentRendering : KindRendering { :>> kindName = "UseEnvironment"; :>> kindColor = "#1565C0"; }
    part kindMemoActorRendering : KindRendering { :>> kindName = "MemoActor"; :>> kindColor = "#1565C0"; }
    part kindOperationalCapabilityRendering : KindRendering { :>> kindName = "OperationalCapability"; :>> kindColor = "#1976D2"; }
    part kindWorkflowRendering : KindRendering { :>> kindName = "Workflow"; :>> kindColor = "#0D54A8"; }
    part kindScenarioRendering : KindRendering { :>> kindName = "Scenario"; :>> kindColor = "#0D54A8"; }
    part kindOperativeScenarioRendering : KindRendering { :>> kindName = "OperativeScenario"; :>> kindColor = "#0D54A8"; }
    part kindScenarioStepRendering : KindRendering { :>> kindName = "ScenarioStep"; :>> kindColor = "#0D54A8"; }
    part kindOperativeActionRendering : KindRendering { :>> kindName = "OperativeAction"; :>> kindColor = "#0D54A8"; }
    part kindTaskDifficultyAssessmentRendering : KindRendering { :>> kindName = "TaskDifficultyAssessment"; :>> kindColor = "#D35F05"; }
}
