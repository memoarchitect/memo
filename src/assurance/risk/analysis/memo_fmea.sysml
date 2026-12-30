package memo_assurance_safety_risk_analysis {
    private import Metaobjects::SemanticMetadata;
    private import ScalarValues::*;
    private import memo_core_relationships::*;   // MemoRelationship

    private import memo_core_common::*;
    private import memo_core_enumerations_core::*;
    private import memo_core_enumerations_risk::*;
    private import memo_assurance_safety_risk::*;   // RiskItem

    part def FMEAWorksheet specializes AnalysisArtifact {
        @MemoIdentity { :>> label = "FMEA worksheet"; }
        attribute analysisScope : String;
        attribute standardReference : String;
        attribute analysisBasis : String;
        attribute revisionDate : String;
        attribute reviewer : String;
    }
    // An FMEA worksheet row states, on one line, what fails, what that does,
    // how likely it is, and what controls it. The RPN triple carries the
    // *scoring*; `effect` and `probability` carry the two facts a reader of the
    // row needs in words. They are summaries, not replacements: the modelled
    // form of an effect is a FailureEffect linked by Causes, and the modelled
    // form of a control is a RiskControlMeasure linked by
    // Mitigates(mitigationKind = failureMode) — traversable as
    // `traverse: incoming mitigates`. MEMO deliberately does not add a second
    // failure-mode-to-control relation; one whole/part and one mitigation
    // relation is the lean shape the rest of the ontology already uses.
    // Software failure taxonomy (IEC/TR 80002-1 / software dFMEA).
    enum def SoftwareFailureCategoryKind {
        enum data;
        enum exceptionHandling;
        enum algorithm;
        enum logic;
        enum comparison;
        enum sequencingAndTiming;
        enum memoryAndResources;
        enum interfaceAndMessages;
        enum functionality;
        enum userInterface;
        enum configurationAndUpdate;
        enum security;
    }

    item def FailureMode specializes RiskItem {
        @MemoIdentity { :>> label = "Failure mode"; }
        attribute failureModeKind : FailureModeKind;
        attribute softwareFailureCategory : SoftwareFailureCategoryKind[0..1];
        attribute faultCondition : FaultConditionKind[0..1];
        attribute triggerContext : String[0..1];
        doc /* One-line statement of what this failure does, for the worksheet
             * row. The structured form is a FailureEffect. */
        attribute effect : String[0..1];
        attribute severityRating : Integer;
        doc /* Qualitative likelihood, the ISO 14971 register. `occurrenceRating`
             * is the same fact as an FMEA score; both are kept because an FMEA
             * reports the score and a risk file reports the qualitative band. */
        attribute probability : ProbabilityKind[0..1];
        attribute occurrenceRating : Integer;
        attribute detectionRating : Integer;
        attribute rpn : Integer;
        attribute criticality : CriticalityKind;
        // ISO 14971 §7.5 / IEC 62304 §7.3: confirm whether controls introduce new failure modes.
        attribute assessedForNewFailureModes : Boolean[0..1];
        attribute securityRelated : Boolean[0..1];
        attribute applicableVersions : String[0..*];
    }
    item def FailureEffect specializes RiskItem {
        @MemoIdentity { :>> label = "Failure effect"; }
        attribute effectLevel : FailureEffectLevelKind;
        attribute effectOnPatient : String;
        attribute effectOnOperator : String;
        attribute effectOnSystem : String;
        attribute severity : SeverityKind;
    }
    item def FailureCause specializes RiskItem {
        @MemoIdentity { :>> label = "Failure cause"; }
        attribute causeCategory : FailureCauseCategoryKind;
        attribute causeDescription : String;
        attribute occurrenceRating : ProbabilityKind;
        attribute preventionMethod : String;
    }
    part def DetectionMethod specializes MemoPart {
        @MemoIdentity { :>> label = "Detection method"; }
        attribute methodKind : DetectionMethodKind;
        attribute detectionPoint : String;
        attribute confidence : DetectionKind;
    }
    part def FMEAAction specializes VerifiableElement {
        @MemoIdentity { :>> label = "FMEA action"; }
        attribute actionKind : FMEAActionKind;
        attribute responsible : String;
        attribute targetCompletionDate : String;
        attribute revisedRpn : Integer;
    }
    part def FaultTree specializes AnalysisArtifact {
        @MemoIdentity { :>> label = "Fault tree"; }
        attribute standardReference : String;
        attribute analysisScope : String;
        attribute topEventDescription : String;
        attribute cutSetSummary : String;
        attribute revisionDate : String;
    }
    part def FaultTreeNode specializes MemoPart {
        @MemoIdentity { :>> label = "Fault tree node"; }
        attribute eventKind : FaultTreeEventKind;
        attribute causeBranch : String[0..1];
        attribute probability : Real;
        attribute failureRate : Real;
        attribute exposureTime : Real;
        attribute gateKind : FaultTreeGateKind;
        attribute kValue : Integer;
        attribute nValue : Integer;
    }
    item def MinimalCutSet specializes RiskItem {
        @MemoIdentity { :>> label = "Minimal cut set"; }
        attribute cutSetOrder : Integer;
        attribute probability : Real;
        attribute involvedEvents : String;
        attribute significance : String;
    }
    part def HAZOPStudy specializes AnalysisArtifact {
        @MemoIdentity { :>> label = "HAZOP study"; }
        attribute standardReference : String;
        attribute processDescription : String;
        attribute studyScope : String;
        attribute teamComposition : String;
    }
    part def HAZOPNode specializes MemoPart {
        @MemoIdentity { :>> label = "HAZOP node"; }
        attribute nodeDescription : String;
        attribute designIntent : String;
        attribute operatingConditions : String;
    }
    item def HAZOPDeviation specializes RiskItem {
        @MemoIdentity { :>> label = "HAZOP deviation"; }
        attribute guideWord : HAZOPGuideWordKind;
        attribute parameter : String;
        attribute cause : String;
        attribute consequence : String;
        attribute existingSafeguard : String;
        attribute severity : SeverityKind;
        attribute likelihood : ProbabilityKind;
        attribute recommendation : String;
    }

    // ── Relations owned by this package ─────────────────────────────
    // Moved out of memo_core_relationships: their ends are typed against
    // types declared here, and core must not depend on a domain package.
    // Causes unifies the former causal edges of the ISO 14971 / FMEA / FTA
    // chains — CausesEffect, CausedBy, ContributesToHazard, LeadsToHazard,
    // OriginatesFrom, UseErrorLeadsToHazard — keyed by causeKind. cause is the
    // originating element, effect the consequence.
    enum def CauseKind {
        enum failureCausesEffect;
        enum failureCausedBy;
        enum contributesToHazard;
        enum leadsToHazard;
        enum originatesFrom;
        enum useErrorLeadsToHazard;
    }
    connection def Causes :> MemoRelationship {
        @MemoIdentity { :>> label = "Causes"; }
        attribute causeKind : CauseKind;
        // Untyped both ways, because CauseKind spans metaclasses: a failure
        // mode or cause (items) causes an effect, a component or use error
        // (parts) originates one, and `originatesFrom` ends at a fault-tree
        // node, which is a part. No single type covers either end; the
        // admissible kinds are CR-ONT-082 and CR-ONT-083.
        end cause :>> source;
        end effect :>> target;
    }
    abstract connection causesLinks : Causes[*];
    metadata def <causes> CausesMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::ConnectionDefinition;
        :> annotatedElement : SysML::ConnectionUsage;
        :>> baseType = causesLinks meta SysML::Usage;
    }
    connection def DetectedBy :> MemoRelationship {
        @MemoIdentity { :>> label = "Detected by"; }
        end failureMode : FailureMode :>> source;
        end detectionMethod : DetectionMethod :>> target;
    }
    abstract connection detectedByLinks : DetectedBy[*];
    metadata def <detectedBy> DetectedByMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::ConnectionDefinition;
        :> annotatedElement : SysML::ConnectionUsage;
        :>> baseType = detectedByLinks meta SysML::Usage;
    }
    connection def InputToGate :> MemoRelationship {
        @MemoIdentity { :>> label = "Input to gate"; }
        end input : FaultTreeNode :>> source;
        end gate : FaultTreeNode :>> target;
    }
    abstract connection inputToGateLinks : InputToGate[*];
    metadata def <inputToGate> InputToGateMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::ConnectionDefinition;
        :> annotatedElement : SysML::ConnectionUsage;
        :>> baseType = inputToGateLinks meta SysML::Usage;
    }
    connection def ProducesEvent :> MemoRelationship {
        @MemoIdentity { :>> label = "Produces event"; }
        end gate : FaultTreeNode :>> source;
        end eventElement : FaultTreeNode :>> target;
    }
    abstract connection producesEventLinks : ProducesEvent[*];
    metadata def <producesEvent> ProducesEventMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::ConnectionDefinition;
        :> annotatedElement : SysML::ConnectionUsage;
        :>> baseType = producesEventLinks meta SysML::Usage;
    }
    connection def ContainsEvent :> MemoRelationship {
        @MemoIdentity { :>> label = "Contains event"; }
        end cutSet : MinimalCutSet :>> source;
        end eventElement : FaultTreeNode :>> target;
    }
    abstract connection containsEventLinks : ContainsEvent[*];
    metadata def <containsEvent> ContainsEventMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::ConnectionDefinition;
        :> annotatedElement : SysML::ConnectionUsage;
        :>> baseType = containsEventLinks meta SysML::Usage;
    }
    connection def IdentifiesHazard :> MemoRelationship {
        @MemoIdentity { :>> label = "Identifies hazard"; }
        end deviation : HAZOPDeviation :>> source;
        end hazard : Hazard :>> target;
    }
    abstract connection identifiesHazardLinks : IdentifiesHazard[*];
    metadata def <identifiesHazard> IdentifiesHazardMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::ConnectionDefinition;
        :> annotatedElement : SysML::ConnectionUsage;
        :>> baseType = identifiesHazardLinks meta SysML::Usage;
    }
    connection def HasFailureMode :> MemoRelationship {
        @MemoIdentity { :>> label = "Has failure mode"; }
        attribute :>> isTrace = true;
        end element : MemoPart :>> source;
        end failureMode : FailureMode :>> target;
    }
    abstract connection hasFailureModeLinks : HasFailureMode[*];
    metadata def <hasFailureMode> HasFailureModeMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::ConnectionDefinition;
        :> annotatedElement : SysML::ConnectionUsage;
        :>> baseType = hasFailureModeLinks meta SysML::Usage;
    }
}
