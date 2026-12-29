package memo_assurance_safety_risk {
    private import Metaobjects::SemanticMetadata;
    private import ScalarValues::*;
    private import memo_core_relationships::*;   // MemoRelationship

    private import memo_core_common::*;
    private import memo_core_enumerations_core::*;
    private import memo_core_enumerations_risk::*;

    // ISO 14971 / IEC 62366-1 risk-analysis input. A model element so hazards,
    // scenarios, requirements, and DHF records can trace to the foreseeable
    // misuse that motivated them. Its counterpart, IntendedUse, is now the
    // operational-world root (memo_architecture_operational_structure::IntendedUse,
    // a MemoMission).
    part def ReasonablyForeseeableMisuse specializes MemoPart {
        @MemoIdentity { :>> label = "Reasonably foreseeable misuse"; }
        attribute misuseContext : String;
        attribute foreseeableBasis : String;
        attribute affectedUseContext : String;
    }

    // Fault condition under which a cause or failure mode occurs (IEC 60601-1 §4.7).
    enum def FaultConditionKind {
        enum normalUse;
        enum singleFault;
        enum multipleFaults;
    }

    // Which risk parameter a control reduces on a specific Risk (ISO 14971 §7.1).
    enum def RiskControlEffectKind {
        enum probability;
        enum severity;
        enum both;
        enum none;
    }

    part def Risk specializes RiskDriver {
        @MemoIdentity { :>> label = "Risk"; }
        attribute probabilityEstimate : ProbabilityKind;
        attribute severityEstimate : SeverityKind;
        // Optional ISO 14971 Annex C split: P1 (situation occurs) and P2 (situation leads to harm).
        attribute p1Estimate : ProbabilityKind[0..1];
        attribute p2Estimate : ProbabilityKind[0..1];
        attribute riskLevel : CriticalityKind;
        attribute riskZone : String[0..1];
        attribute acceptability : RiskAcceptabilityKind;
        attribute estimationBasis : String;
        attribute analysisContext : String;
        attribute foreseeableMisuseIncluded : Boolean;
        doc /* The risk that remains after the controls (ISO 14971 clause 7) is the same risk
             * re-estimated, so a register that holds one row per risk states it here. A
             * ResidualRisk part is for a model that evaluates it as an element of its own. */
        attribute residualProbabilityEstimate : ProbabilityKind[0..1];
        attribute residualSeverityEstimate : SeverityKind[0..1];
        attribute residualRiskZone : String[0..1];
        attribute residualBenefitRiskRequired : Boolean[0..1];
        attribute reducedAsFarAsPossible : Boolean[0..1];
        attribute benefitOutweighsRisk : Boolean[0..1];
        attribute discloseToUser : Boolean[0..1];
        attribute disclosureLocation : String[0..1];
        attribute applicableVersions : String[0..*];
    }
    part def ResidualRisk specializes Risk {
        @MemoIdentity { :>> label = "Residual risk"; }
        attribute benefitRiskRequired : Boolean;
    }
    part def RiskMatrix specializes MemoPart {
        @MemoIdentity { :>> label = "Risk matrix"; }
        attribute probabilityScaleDefinition : String;
        attribute severityScaleDefinition : String;
        attribute detectionScaleDefinition : String[0..1];
        attribute scoringMethod : String[0..1];
        attribute riskLevelMapping : String;
        attribute acceptabilityThresholds : String;
        attribute zoneActions : String[0..1];
        attribute effectiveDate : String[0..1];
    }
    // A risk decomposes into the ISO 14971 chain below: a Hazard,
    // SequenceOfEvents, HazardousSituation and Harm are independent elements,
    // not owned by a risk, because the same hazard is the hazard of many risks.
    // A Risk is linked to each by EstimatedFor, and the chain runs through
    // TracesRisk / LeadsToHarm, with ResidualRisk after mitigation. The risk
    // itself is reached by EstimatedFor / ReducedBy / EvaluatedIn below. A
    // device characteristic whose implementation, failure, or misuse can affect
    // safety. This is the modelable output of ISO 14971 §5.3.
    part def SafetyRelatedCharacteristic specializes MemoPart {
        @MemoIdentity { :>> label = "Safety related characteristic"; }
        attribute characteristic : String;
        attribute safetyImpact : String;
        attribute normalUseRelevant : Boolean;
        attribute faultConditionRelevant : Boolean;
        // ISO/TR 24971 Annex A screening checklist fields.
        attribute applicable : Boolean[0..1];
        attribute response : String[0..1];
        attribute limits : String[0..1];
    }
    // ─── Risk-element base ──────────────────────────────────────────
    // The common supertype of the item-based elements an ISO 14971 / FMEA /
    // FTA chain relates: hazards, sequences of events, hazardous situations,
    // harms, causes, failure modes, fault-tree events, cut sets, HAZOP
    // deviations, vulnerabilities.
    //
    // It exists so the risk relations can TYPE their ends. Before it, every
    // one of them (Causes, TracesRisk, DetectedBy, InputToGate, ProducesEvent,
    // ContainsEvent, IdentifiesHazard, Mitigates, ImpactsSafety) fell back to
    // MemoPart — which every element in MEMO is — so the authoring picker
    // offered fault-tree edges when linking a screen to a requirement.
    //
    // It is deliberately an `item def` and deliberately does NOT cover Risk /
    // ResidualRisk / RiskMatrix, which are parts: a risk is an assessed
    // judgement about a chain, not a link in it, and it is reached by
    // AssessedAgainst instead. One base per metaclass is the right shape here
    // — forcing the two families under one supertype would put a hazard and a
    // risk matrix back in the same picker.
    abstract item def RiskItem specializes MemoItem {
        @MemoIdentity { :>> label = "Risk item"; }
    }

    item def Hazard specializes RiskItem {
        @MemoIdentity { :>> label = "Hazard"; }
        attribute hazardType : HazardTypeKind;
        attribute subcategory : String[0..1];
        attribute energyOrAgent : String[0..1];
        attribute severity : SeverityKind;
        attribute foreseeable : Boolean;
    }
    item def SequenceOfEvents specializes RiskItem {
        @MemoIdentity { :>> label = "Sequence of events"; }
        attribute initiatingEvent : String;
        attribute contributingFactors : String;
    }
    // A categorized root cause in a hazard causal tree (FDA GIIP
    // taxonomy pattern: cause -> hazard -> hazardous situation -> harm;
    // several HazardCause elements may converge on one Hazard).
    item def HazardCause specializes RiskItem {
        @MemoIdentity { :>> label = "Hazard cause"; }
        attribute causeSource : CauseSourceKind;
        attribute conditionType : FaultConditionKind[0..1];
        attribute contributingFactors : String;
    }
    item def HazardousSituation specializes RiskItem {
        @MemoIdentity { :>> label = "Hazardous situation"; }
        attribute exposedPersons : String;
        attribute operatingCondition : String;
        attribute clinicalPhase : String[0..1];
        // ISO 14971 P1: probability that the hazardous situation occurs.
        attribute probabilityOfOccurrence : ProbabilityKind;
    }
    item def Harm specializes RiskItem {
        @MemoIdentity { :>> label = "Harm"; }
        attribute harmCategory : String[0..1];
        attribute clinicalImpact : String;
        attribute reversibility : String;
        attribute interventionRequired : String[0..1];
        attribute severity : SeverityKind;
    }
    part def RiskControlMeasure specializes VerifiableElement {
        @MemoIdentity { :>> label = "Risk control measure"; }
        attribute controlKind : RiskControlKind;
        attribute implementationKind : RiskControlImplementationKind;
        attribute priorityRationale : String[0..1];
        attribute verificationStatus : String;
        // ISO 14971 §7.2 separates implementation verification from effectiveness verification.
        attribute implementationStatus : String[0..1];
        attribute effectivenessStatus : String[0..1];
        // ISO 14971 §7.5: explicit assessment of whether the control introduces a new risk.
        attribute introducesNewRisk : Boolean[0..1];
    }
    part def Benefit specializes MemoPart {
        @MemoIdentity { :>> label = "Benefit"; }
        attribute beneficialOutcome : String;
        attribute beneficiary : String;
        attribute clinicalSignificance : String;
        attribute supportingEvidence : String;
    }
    part def OverallResidualRiskEvaluation specializes MemoPart {
        @MemoIdentity { :>> label = "Overall residual risk evaluation"; }
        attribute conclusion : String;
        attribute reviewer : String;
    }

    // ── Relations owned by this package ─────────────────────────────
    // Moved out of memo_core_relationships: their ends are typed against
    // types declared here, and core must not depend on a domain package.
    // ISO 14971 risk chain — distinct sequence-of-events relations over risk elements.
    connection def TracesRisk :> MemoRelationship {
        @MemoIdentity { :>> label = "Traces risk"; }
        attribute :>> isTrace = true;
        end sourceRiskElement : RiskItem :>> source;
        end targetRiskElement : RiskItem :>> target;
    }
    abstract connection tracesRiskLinks : TracesRisk[*];
    metadata def <tracesRisk> TracesRiskMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::ConnectionDefinition;
        :> annotatedElement : SysML::ConnectionUsage;
        :>> baseType = tracesRiskLinks meta SysML::Usage;
    }
    // The final ISO 14971 chain edge. P2 is the conditional probability that
    // the hazardous situation results in the harm.
    connection def LeadsToHarm :> MemoRelationship {
        @MemoIdentity { :>> label = "Leads to harm"; }
        attribute conditionalProbability : ProbabilityKind;
        end hazardousSituation : HazardousSituation :>> source;
        end resultingHarm : Harm :>> target;
    }
    abstract connection leadsToHarmLinks : LeadsToHarm[*];
    metadata def <leadsToHarm> LeadsToHarmMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::ConnectionDefinition;
        :> annotatedElement : SysML::ConnectionUsage;
        :>> baseType = leadsToHarmLinks meta SysML::Usage;
    }
    // Where in the work a hazard can arise: the step, or the scenario when it is
    // the order of the steps that causes it (IEC 62366-1 3.9's hazard-related use
    // scenario). The hazards of a scenario are its own and its steps'. The target
    // is any action, so a step of a clinical, operational or functional flow. It is
    // declared HERE because assurance may depend on architecture and not the reverse.
    connection def HazardArisesIn :> MemoRelationship {
        @MemoIdentity { :>> label = "Hazard arises in"; }
        attribute :>> isTrace = true;
        end hazard : RiskItem :>> source;
        end hazardousAction : MemoAction :>> target;
    }
    abstract connection hazardArisesInLinks : HazardArisesIn[*];
    metadata def <hazardArisesIn> HazardArisesInMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::ConnectionDefinition;
        :> annotatedElement : SysML::ConnectionUsage;
        :>> baseType = hazardArisesInLinks meta SysML::Usage;
    }
    connection def AssessedAgainst :> MemoRelationship {
        @MemoIdentity { :>> label = "Assessed against"; }
        end risk : Risk :>> source;
        end riskMatrix : RiskMatrix :>> target;
    }
    abstract connection assessedAgainstLinks : AssessedAgainst[*];
    metadata def <assessedAgainst> AssessedAgainstMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::ConnectionDefinition;
        :> annotatedElement : SysML::ConnectionUsage;
        :>> baseType = assessedAgainstLinks meta SysML::Usage;
    }
    // A risk is not a link in the chain (see RiskItem), so TracesRisk cannot
    // reach it. These three say which hazardous situation or harm a risk was
    // estimated for (ISO 14971 §5.5), which control reduced it to a residual
    // risk (§7), and which overall evaluation covered that residual (§8). Named
    // from the risk's side, like AssessedAgainst.
    connection def EstimatedFor :> MemoRelationship {
        @MemoIdentity { :>> label = "Estimated for"; }
        end risk : Risk :>> source;
        end riskElement : RiskItem :>> target;
    }
    abstract connection estimatedForLinks : EstimatedFor[*];
    metadata def <estimatedFor> EstimatedForMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::ConnectionDefinition;
        :> annotatedElement : SysML::ConnectionUsage;
        :>> baseType = estimatedForLinks meta SysML::Usage;
    }
    connection def ReducedBy :> MemoRelationship {
        @MemoIdentity { :>> label = "Reduced by"; }
        // Effect of this specific control on this specific risk (ISO 14971 §7.1):
        // the same control may reduce one risk and leave another unchanged.
        attribute parameterChanged : RiskControlEffectKind[0..1];
        attribute reductionAmount : String[0..1];
        attribute reductionRationale : String[0..1];
        end residualRisk : Risk :>> source;
        end control : RiskControlMeasure :>> target;
    }
    abstract connection reducedByLinks : ReducedBy[*];
    metadata def <reducedBy> ReducedByMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::ConnectionDefinition;
        :> annotatedElement : SysML::ConnectionUsage;
        :>> baseType = reducedByLinks meta SysML::Usage;
    }
    connection def EvaluatedIn :> MemoRelationship {
        @MemoIdentity { :>> label = "Evaluated in"; }
        end residualRisk : ResidualRisk :>> source;
        end evaluation : OverallResidualRiskEvaluation :>> target;
    }
    abstract connection evaluatedInLinks : EvaluatedIn[*];
    metadata def <evaluatedIn> EvaluatedInMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::ConnectionDefinition;
        :> annotatedElement : SysML::ConnectionUsage;
        :>> baseType = evaluatedInLinks meta SysML::Usage;
    }
    // Mitigates unifies the control/action → risk-element edges of the
    // ISO 14971 / FMEA / FTA / cyber chains — MitigatesHazard,
    // MitigatesVulnerability, MitigatedByControl, BrokenByControl,
    // AddressedByAction — keyed by mitigationKind. control is the mitigating
    // control/action; mitigatedElement is the hazard/vulnerability/failure/cut set.
    enum def MitigationKind {
        enum hazard;
        enum threat;
        enum vulnerability;
        enum failureMode;
        enum cutSet;
        enum fmeaAction;
    }
    connection def Mitigates :> MemoRelationship {
        @MemoIdentity { :>> label = "Mitigates"; }
        attribute :>> isTrace = true;
        attribute mitigationKind : MitigationKind;
        // Untyped: controls/hazards may be item defs (RiskControlMeasure, Hazard, …)
        // or part-based threats (Threat specializes RiskDriver).
        end control :>> source;
        end mitigatedElement :>> target;
    }
    abstract connection mitigatesLinks : Mitigates[*];
    metadata def <mitigates> MitigatesMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::ConnectionDefinition;
        :> annotatedElement : SysML::ConnectionUsage;
        :>> baseType = mitigatesLinks meta SysML::Usage;
    }

    // ISO 14971 clause 7.4: where the residual risk is judged unacceptable, the benefit of the intended use is
    // weighed against it. Nothing in the chain reached a Benefit, which is a part and not a RiskItem, and the
    // generic relations that accept the pair say something else (`causes` between a benefit and a risk would say
    // the benefit gives rise to it). Named from the benefit's side, the way AssessedAgainst is from the risk's.
    connection def WeighedAgainst :> MemoRelationship {
        @MemoIdentity { :>> label = "Weighed against"; }
        end benefit : Benefit :>> source;
        end risk : Risk :>> target;
    }
    abstract connection weighedAgainstLinks : WeighedAgainst[*];
    metadata def <weighedAgainst> WeighedAgainstMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::ConnectionDefinition;
        :> annotatedElement : SysML::ConnectionUsage;
        :>> baseType = weighedAgainstLinks meta SysML::Usage;
    }
    // A risk control implemented by a UI element or by task design
    // (confirmation dialog, lockout, guarded control).
    connection def ControlImplementedBy :> MemoRelationship {
        @MemoIdentity { :>> label = "Control implemented by"; }
        attribute :>> isTrace = true;
        end riskControl : RiskControlMeasure :>> source;
        end implementingElement :>> target;
    }
    abstract connection controlImplementedByLinks : ControlImplementedBy[*];
    metadata def <controlImplementedBy> ControlImplementedByMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::ConnectionDefinition;
        :> annotatedElement : SysML::ConnectionUsage;
        :>> baseType = controlImplementedByLinks meta SysML::Usage;
    }
    part def RiskDriver specializes RequirementDriver {
        @MemoIdentity { :>> label = "Risk driver"; } attribute driverKind : String; }
}
