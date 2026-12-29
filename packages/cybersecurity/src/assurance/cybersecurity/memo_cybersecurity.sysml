// Cybersecurity (FDA premarket cybersecurity guidance 2023, AAMI TIR57).
// What an element is linked to is a relation, not a string naming it: a
// security requirement's source threat is `DerivesCyberRequirement`, not a
// `derivedFromThreat` id, and an asset's threats are `ThreatenedBy`. Which
// layer an element belongs to is its package; an asset or a vulnerability
// that lives in the architecture points at that element with a typed ref.
// `ThreatenedBy` lives here rather than in memo_core_relationships because
// its ends are typed against CybersecurityAsset and Threat.
package memo_assurance_cybersecurity {
    private import Metaobjects::SemanticMetadata;
    private import ScalarValues::*;
    private import memo_core_relationships::*;   // MemoRelationship

    private import memo_core_common::*;
    private import memo_core_enumerations_core::*;
    private import memo_core_enumerations_risk::*;
    private import memo_core_enumerations_cybersecurity::*;
    private import memo_architecture_operational_context_actors::*;
    private import memo_assurance_requirements::*;
    private import memo_assurance_safety_risk::*;
    private import memo_assurance_verification_validation::*;
    private import memo_architecture_operational_scenarios::*;
    private import memo_architecture_implementation_software_structure::SBOMEntry;

    part def CybersecurityAsset specializes MemoPart {
        @MemoIdentity { :>> label = "Cybersecurity asset"; }
        attribute assetKind : AssetKind;
        attribute confidentialityNeed : SecurityNeedKind;
        attribute integrityNeed : SecurityNeedKind;
        attribute availabilityNeed : SecurityNeedKind;
        attribute privacyRelevant : Boolean;
        attribute safetyRelevant : Boolean;
        attribute assetOwner : String;
        attribute classification : String;
        attribute informationDomain : InformationDomainKind[0..1];
        // The architecture elements that store, process or are this asset.
        ref holder : MemoPart[0..*];
        // The items this asset stands for, where it is information: the same
        // items the flows between ports carry.
        ref protectedItem : MemoItem[0..*];
    }

    // Information at rest: which items an element keeps, and whether they are
    // encrypted there. An asset's `holder` can also process the information or
    // be the asset, so it does not say that something is stored.
    part def StoredInformation specializes MemoPart {
        @MemoIdentity { :>> label = "Stored information"; }
        ref storedItem : MemoItem[1..*];
        ref storedIn : MemoPart[1..*];
        // Left unset while not known: unset is not the same as no.
        attribute encryptedAtRest : Boolean[0..1];
    }

    // What the information is for, which decides who may read or change it.
    // Carrier information is what a protocol adds to move the rest.
    enum def InformationDomainKind {
        enum application;
        enum security;
        enum maintenance;
        enum carrier;
    }

    // Where one assessment draws its line. The architecture is not marked, so
    // two assessments of the same system can draw it differently. An assessed
    // unit is judged as a whole: what is inside it is not an entry point of its
    // own. Everything not inside the assessed system is outside; an element
    // that is modeled inside it but not assessed is named in `outsideElement`.
    part def SecurityAssessmentScope specializes MemoPart {
        @MemoIdentity { :>> label = "Security assessment scope"; }
        ref assessedSystem : MemoPart[1..*];
        ref assessedUnit : MemoPart[0..*];
        ref outsideElement : MemoPart[0..*];
    }

    part def AttackSurface specializes MemoPart {
        @MemoIdentity { :>> label = "Attack surface"; }
        attribute entryPointKind : InterfaceKind;
        attribute exposureLevel : String;
        attribute reachableFrom : String;
        // The people, systems and threat actors that can reach it.
        ref reachableBy : MemoPart[0..*];
        attribute authenticationExpected : Boolean;
        // Left unset while not known: unset is not the same as no.
        attribute wireless : Boolean[0..1];
        attribute encrypted : Boolean[0..1];
        // The ports or interfaces of the architecture this entry point is.
        ref exposedElement : MemoElement[0..*];
    }

    // A place the architecture leaves open that the team looked at and decided
    // is not a way in, with the reason. One decision can cover several ports,
    // such as every end of a passive cable.
    part def AttackSurfaceExclusion specializes MemoPart {
        @MemoIdentity { :>> label = "Attack surface exclusion"; }
        ref excludedElement : MemoElement[1..*];
        attribute exclusionReason : String;
        attribute assessor : String[0..1];
        attribute assessmentDate : String[0..1];
    }

    part def Threat specializes RiskDriver {
        @MemoIdentity { :>> label = "Threat"; }
        // The STRIDE categories, and the two MEMO adds to them. One threat can
        // be in several: unsigned firmware is tampering, and elevation of
        // privilege when it then runs with more rights.
        attribute threatCategory : ThreatCategoryKind[1..*];
        attribute attackVector : String;
        attribute threatSource : String;
        attribute precondition : String;
        attribute affectedConcern : ConcernKind;
    }

    item def Vulnerability specializes RiskItem {
        @MemoIdentity { :>> label = "Vulnerability"; }
        attribute weakness : String;
        attribute exploitability : String[0..1];
        attribute discoveryMethod : String[0..1];
        // The published identifiers: `CWE-347` for the kind of weakness, `CVE-2024-12345`
        // for the record. A weakness found in the product's own code has no CVE.
        attribute cweReference : String[0..*];
        attribute cveReference : String[0..1];
        attribute remediable : Boolean[0..1];
        // The CVSS rating: `cvssBaseScore` is the 0.0-10.0 numeric score and
        // `cvssVector` the vector string, which starts with the CVSS version.
        attribute cvssBaseScore : Real[0..1];
        attribute cvssVector : String[0..1];
        // The architecture elements and software versions the weakness is in.
        // Whether it can be exploited there is a `VulnerabilityAssessment`.
        ref affectedElement : MemoPart[0..*];
    }

    item def CyberHazard specializes Hazard {
        @MemoIdentity { :>> label = "Cyber hazard"; }
        attribute securityImpact : String;
        attribute safetyImpact : String;
        attribute privacyImpact : String;
        attribute operationalImpact : String;
    }

    part def CyberRisk specializes Risk {
        @MemoIdentity { :>> label = "Cyber risk"; }
        attribute exploitabilityEstimate : String;
        attribute attackComplexity : String;
        attribute detectability : DetectionKind;
        attribute essentialPerformanceImpact : String;
        attribute patientSafetyContribution : String;
    }

    part def CyberMitigation specializes RiskControlMeasure {
        @MemoIdentity { :>> label = "Cyber mitigation"; }
        attribute cyberControlKind : CyberControlKind;
        attribute securityMechanism : String;
        attribute verificationExpectation : String;
        attribute hardeningScope : String;
        // The control of a published catalog this mitigation corresponds to:
        // the catalog with its edition, and the identifiers in it.
        attribute controlCatalog : String[0..1];
        attribute controlReference : String[0..*];
        // The elements this mitigation protects. The element that carries it
        // out is linked by `ControlImplementedBy`, and is often another one.
        ref protectedElement : MemoPart[0..*];
    }

    requirement def SecurityRequirement :> Requirement {
        @MemoIdentity { :>> label = "Security requirement"; }
        attribute securityObjective : String;
    }

    part def TrustBoundary specializes InterfaceElement {
        @MemoIdentity { :>> label = "Trust boundary"; }
        attribute boundaryType : String;
        attribute crossingConstraint : String;
        attribute trustAssumption : String;
        // The elements inside the boundary: those that share its controls. One
        // element can be inside several, such as a network and a room.
        ref enclosedElement : MemoPart[0..*];
    }

    // ── Product-security and threat-intelligence extensions ─────────
    // The first six are STRIDE. `privacyLoss` and `supplyChain` are MEMO's own.
    enum def ThreatCategoryKind {
        enum spoofing;
        enum tampering;
        enum repudiation;
        enum informationDisclosure;
        enum denialOfService;
        enum elevationOfPrivilege;
        enum privacyLoss;
        enum supplyChain;
    }

    enum def ThreatActorKind {
        enum insider;
        enum serviceTechnician;
        enum opportunistic;
        enum cybercriminal;
        enum nationState;
        enum supplyChain;
    }
    enum def ThreatCapabilityKind {
        enum low;
        enum moderate;
        enum high;
        enum advanced;
    }
    enum def ThreatAccessKind {
        enum physical;
        enum local;
        enum network;
        enum remote;
        enum supplyChain;
    }
    enum def AttackTechniqueFrameworkKind {
        enum mitreAttackIcs;
        enum mitreEmb3d;
        enum capec;
        enum other;
    }
    enum def SecurityObjectiveKind {
        enum confidentiality;
        enum integrity;
        enum availability;
        enum authenticity;
        enum accountability;
        enum privacy;
        enum safety;
    }
    enum def CyberAssumptionValidityKind {
        enum valid;
        enum reviewDue;
        enum invalid;
        enum retired;
    }
    // The answer to: can this vulnerability be exploited in this software, in
    // this system? The four statuses of VEX (Vulnerability Exploitability
    // eXchange).
    enum def ExploitabilityStatusKind {
        enum underInvestigation;
        enum notAffected;
        enum affected;
        enum fixed;
    }
    // Why a product is not affected: the five reasons VEX accepts.
    enum def NotAffectedReasonKind {
        enum componentNotPresent;
        enum vulnerableCodeNotPresent;
        enum vulnerableCodeNotInExecutePath;
        enum vulnerableCodeNotControllableByAdversary;
        enum inlineMitigationsExist;
    }
    enum def SecurityFindingStatusKind {
        enum open;
        enum inRemediation;
        enum accepted;
        enum closed;
    }
    enum def PostmarketProcessKind {
        enum monitoring;
        enum vulnerabilityDisclosure;
        enum patching;
        enum incidentResponse;
    }
    enum def CyberRiskAssessmentStageKind {
        enum inherent;
        enum residual;
    }

    // A threat is an actor of its own: it takes part from outside the system, as
    // MemoActor says. What kind of threat it is goes in threatActorKind; the
    // inherited actorKind names a user role and is not set on a threat.
    part def ThreatActor specializes MemoActor {
        @MemoIdentity { :>> label = "Threat actor"; }
        attribute threatActorKind : ThreatActorKind;
        attribute motivation : String;
        attribute capability : ThreatCapabilityKind;
        attribute accessMode : ThreatAccessKind;
        attribute organization : String;
    }

    part def AttackTechnique specializes MemoPart {
        @MemoIdentity { :>> label = "Attack technique"; }
        attribute framework : AttackTechniqueFrameworkKind;
        attribute externalId : String;
        attribute tactic : String;
        attribute platform : String;
        attribute techniqueVersion : String;
    }

    part def SecurityProperty specializes MemoPart {
        @MemoIdentity { :>> label = "Security property"; }
        attribute objectiveKind : SecurityObjectiveKind;
        attribute impactLevel : CriticalityKind;
        attribute propertyRationale : String;
    }

    part def CybersecurityAssumption specializes MemoPart {
        @MemoIdentity { :>> label = "Cybersecurity assumption"; }
        attribute statement : String;
        attribute owner : String;
        attribute reviewDate : String;
        attribute expirationDate : String;
        attribute validity : CyberAssumptionValidityKind;
    }

    // The path's narrative is the inherited `pathSummary`.
    action def AttackPath specializes OperativeScenario {
        @MemoIdentity { :>> label = "Attack path"; }
        attribute entryPoint : String;
        attribute attackGoal : String;
        attribute defaultCategory : ThreatCategoryKind[0..1];
        attribute securityObjective : String;
        ref abuseCase : OperativeScenario[0..1];
    }

    // Security assessment: a case is the planned activity (penetration test,
    // static or dynamic analysis, composition analysis), a report is the
    // evidence it produced, and a finding is one result in the report.
    // The case is a verification case: it checks the security requirements,
    // and `ProducesEvidence` already links a verification case to what it
    // produced. The method is stated once, on the case; a finding is one
    // type whose method-specific descriptors are optional, as Interface's
    // are. A finding is traced to its vulnerability by
    // `IdentifiesVulnerability`, and from there to the SBOM entry by
    // `AffectsSBOMEntry`.
    enum def SecurityAssessmentMethodKind {
        enum penetrationTest;
        enum sast;
        enum dast;
        enum sca;
    }
    verification def SecurityAssessmentCase :> VerificationCase {
        @MemoIdentity { :>> label = "Security assessment case"; }
        attribute assessmentMethod : SecurityAssessmentMethodKind;
        ref assessmentScope : SecurityAssessmentScope[0..1];
        attribute toolName : String;
        attribute toolVersion : String;
    }
    part def SecurityFinding specializes MemoEvidence {
        @MemoIdentity { :>> label = "Security finding"; }
        attribute findingIdentifier : String;
        attribute severity : CriticalityKind;
        attribute cvssBaseScore : Real;
        attribute cvssVector : String;
        attribute findingStatus : SecurityFindingStatusKind;
        attribute retestDate : String;
        // method-specific (optional)
        attribute weaknessReference : String[0..1];   // CWE identifier (SAST)
        attribute sourceLocation : String[0..1];      // file and line (SAST)
        attribute testedEndpoint : String[0..1];      // URL or interface (DAST)
    }
    part def SecurityAssessmentReport specializes MemoEvidence {
        @MemoIdentity { :>> label = "Security assessment report"; }
        attribute reportDate : String;
        attribute assessor : String;
        part finding : SecurityFinding[0..*];
    }

    action def PostmarketProcess specializes MemoAction {
        @MemoIdentity { :>> label = "Postmarket process"; }
        attribute processKind : PostmarketProcessKind;
        attribute owner : String;
        attribute cadence : String;
        attribute serviceLevelTarget : String;
    }

    // A CyberRisk remains the stable risk identity. Assessments record its
    // pre-control (inherent) and post-control (residual) states without
    // duplicating the risk itself.
    part def CyberRiskAssessment specializes MemoPart {
        @MemoIdentity { :>> label = "Cyber risk assessment"; }
        attribute assessmentStage : CyberRiskAssessmentStageKind;
        attribute probabilityEstimate : ProbabilityKind;
        attribute severityEstimate : SeverityKind;
        attribute riskLevel : CriticalityKind;
        attribute acceptability : RiskAcceptabilityKind;
        attribute controlsAppliedSummary : String;
        attribute assessmentDate : String;
        attribute assessor : String;
        attribute approver : String;
    }

    // One decision about a vulnerability, for one software version and system.
    // The Vulnerability stays one element however many it is judged for. A
    // decision is not edited: a later one names it in `earlierAssessment`.
    part def VulnerabilityAssessment specializes MemoPart {
        @MemoIdentity { :>> label = "Vulnerability assessment"; }
        attribute exploitabilityStatus : ExploitabilityStatusKind;
        attribute notAffectedReason : NotAffectedReasonKind[0..1];
        // Why the product is not affected, what is done about it where it is,
        // or what is being looked at.
        attribute decisionStatement : String[0..1];
        attribute fixedInVersion : String[0..1];
        attribute assessor : String[0..1];
        attribute assessmentDate : String[0..1];
        ref earlierAssessment : VulnerabilityAssessment[0..1];
    }

    // ── Relations owned by this package ─────────────────────────────
    connection def ThreatenedBy :> MemoRelationship {
        @MemoIdentity { :>> label = "Threatened by"; }
        attribute threatRole : String;
        end protectedAsset : CybersecurityAsset :>> source;
        end threat : Threat :>> target;
    }
    abstract connection threatenedByLinks : ThreatenedBy[*];
    metadata def <threatenedBy> ThreatenedByMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::ConnectionDefinition;
        :> annotatedElement : SysML::ConnectionUsage;
        :>> baseType = threatenedByLinks meta SysML::Usage;
    }
    connection def Exploits :> MemoRelationship {
        @MemoIdentity { :>> label = "Exploits"; }
        end threat : Threat :>> source;
        end enablingVulnerability : Vulnerability :>> target;
    }
    abstract connection exploitsLinks : Exploits[*];
    metadata def <exploits> ExploitsMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::ConnectionDefinition;
        :> annotatedElement : SysML::ConnectionUsage;
        :>> baseType = exploitsLinks meta SysML::Usage;
    }
    connection def RealizedByScenario :> MemoRelationship {
        @MemoIdentity { :>> label = "Realized by scenario"; }
        end realizedThreat : RequirementDriver :>> source;
        end scenario : OperativeScenario :>> target;
    }
    abstract connection realizedByScenarioLinks : RealizedByScenario[*];
    metadata def <realizedByScenario> RealizedByScenarioMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::ConnectionDefinition;
        :> annotatedElement : SysML::ConnectionUsage;
        :>> baseType = realizedByScenarioLinks meta SysML::Usage;
    }
    connection def ImpactsSafety :> MemoRelationship {
        @MemoIdentity { :>> label = "Impacts safety"; }
        attribute :>> isTrace = true;
        attribute tracePurpose : String;
        end cyberElement : MemoPart :>> source;
        end safetyElement : RiskItem :>> target;
    }
    abstract connection impactsSafetyLinks : ImpactsSafety[*];
    metadata def <impactsSafety> ImpactsSafetyMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::ConnectionDefinition;
        :> annotatedElement : SysML::ConnectionUsage;
        :>> baseType = impactsSafetyLinks meta SysML::Usage;
    }

    // ── Product-security and threat-intelligence relations ──────────

    connection def HasSecurityProperty :> MemoRelationship {
        @MemoIdentity { :>> label = "Has security property"; }
        end characterizedAsset : CybersecurityAsset :>> source;
        end securityProperty : SecurityProperty :>> target;
    }
    abstract connection hasSecurityPropertyLinks : HasSecurityProperty[*];
    metadata def <hasSecurityProperty> HasSecurityPropertyMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::ConnectionDefinition;
        :> annotatedElement : SysML::ConnectionUsage;
        :>> baseType = hasSecurityPropertyLinks meta SysML::Usage;
    }

    connection def ExposesAsset :> MemoRelationship {
        @MemoIdentity { :>> label = "Exposes asset"; }
        end attackSurface : AttackSurface :>> source;
        end exposedAsset : CybersecurityAsset :>> target;
    }
    abstract connection exposesAssetLinks : ExposesAsset[*];
    metadata def <exposesAsset> ExposesAssetMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::ConnectionDefinition;
        :> annotatedElement : SysML::ConnectionUsage;
        :>> baseType = exposesAssetLinks meta SysML::Usage;
    }

    connection def AttributedToThreatActor :> MemoRelationship {
        @MemoIdentity { :>> label = "Attributed to threat actor"; }
        end attributedThreat : Threat :>> source;
        end threatActor : ThreatActor :>> target;
    }
    abstract connection attributedToThreatActorLinks : AttributedToThreatActor[*];
    metadata def <attributedToThreatActor> AttributedToThreatActorMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::ConnectionDefinition;
        :> annotatedElement : SysML::ConnectionUsage;
        :>> baseType = attributedToThreatActorLinks meta SysML::Usage;
    }

    connection def UsesAttackTechnique :> MemoRelationship {
        @MemoIdentity { :>> label = "Uses attack technique"; }
        end realizedThreat : Threat :>> source;
        end attackTechnique : AttackTechnique :>> target;
    }
    abstract connection usesAttackTechniqueLinks : UsesAttackTechnique[*];
    metadata def <usesAttackTechnique> UsesAttackTechniqueMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::ConnectionDefinition;
        :> annotatedElement : SysML::ConnectionUsage;
        :>> baseType = usesAttackTechniqueLinks meta SysML::Usage;
    }

    connection def IncludesAttackTechnique :> MemoRelationship {
        @MemoIdentity { :>> label = "Includes attack technique"; }
        end attackPath : AttackPath :>> source;
        end attackTechnique : AttackTechnique :>> target;
    }
    abstract connection includesAttackTechniqueLinks : IncludesAttackTechnique[*];
    metadata def <includesAttackTechnique> IncludesAttackTechniqueMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::ConnectionDefinition;
        :> annotatedElement : SysML::ConnectionUsage;
        :>> baseType = includesAttackTechniqueLinks meta SysML::Usage;
    }

    connection def RealizesCyberHazard :> MemoRelationship {
        @MemoIdentity { :>> label = "Realizes cyber hazard"; }
        end realizedThreat : Threat :>> source;
        end resultingCyberHazard : CyberHazard :>> target;
    }
    abstract connection realizesCyberHazardLinks : RealizesCyberHazard[*];
    metadata def <realizesCyberHazard> RealizesCyberHazardMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::ConnectionDefinition;
        :> annotatedElement : SysML::ConnectionUsage;
        :>> baseType = realizesCyberHazardLinks meta SysML::Usage;
    }

    connection def AssessesCyberRisk :> MemoRelationship {
        @MemoIdentity { :>> label = "Assesses cyber risk"; }
        end assessment : CyberRiskAssessment :>> source;
        end assessedRisk : CyberRisk :>> target;
    }
    abstract connection assessesCyberRiskLinks : AssessesCyberRisk[*];
    metadata def <assessesCyberRisk> AssessesCyberRiskMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::ConnectionDefinition;
        :> annotatedElement : SysML::ConnectionUsage;
        :>> baseType = assessesCyberRiskLinks meta SysML::Usage;
    }

    connection def AssessesVulnerability :> MemoRelationship {
        @MemoIdentity { :>> label = "Assesses vulnerability"; }
        attribute :>> isTrace = true;
        end vulnerabilityAssessment : VulnerabilityAssessment :>> source;
        end assessedVulnerability : Vulnerability :>> target;
    }
    abstract connection assessesVulnerabilityLinks : AssessesVulnerability[*];
    metadata def <assessesVulnerability> AssessesVulnerabilityMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::ConnectionDefinition;
        :> annotatedElement : SysML::ConnectionUsage;
        :>> baseType = assessesVulnerabilityLinks meta SysML::Usage;
    }
    // The software, software version or bill of materials entry it is judged in.
    connection def AssessesSoftware :> MemoRelationship {
        @MemoIdentity { :>> label = "Assesses software"; }
        attribute :>> isTrace = true;
        end vulnerabilityAssessment : VulnerabilityAssessment :>> source;
        end assessedSoftware : MemoPart :>> target;
    }
    abstract connection assessesSoftwareLinks : AssessesSoftware[*];
    metadata def <assessesSoftware> AssessesSoftwareMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::ConnectionDefinition;
        :> annotatedElement : SysML::ConnectionUsage;
        :>> baseType = assessesSoftwareLinks meta SysML::Usage;
    }

    connection def IdentifiesVulnerability :> MemoRelationship {
        @MemoIdentity { :>> label = "Identifies vulnerability"; }
        end finding : SecurityFinding :>> source;
        end identifiedVulnerability : Vulnerability :>> target;
    }
    abstract connection identifiesVulnerabilityLinks : IdentifiesVulnerability[*];
    metadata def <identifiesVulnerability> IdentifiesVulnerabilityMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::ConnectionDefinition;
        :> annotatedElement : SysML::ConnectionUsage;
        :>> baseType = identifiesVulnerabilityLinks meta SysML::Usage;
    }

    connection def AffectsSBOMEntry :> MemoRelationship {
        @MemoIdentity { :>> label = "Affects SBOM entry"; }
        end vulnerability : Vulnerability :>> source;
        end affectedComponent : SBOMEntry :>> target;
    }
    abstract connection affectsSBOMEntryLinks : AffectsSBOMEntry[*];
    metadata def <affectsSBOMEntry> AffectsSBOMEntryMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::ConnectionDefinition;
        :> annotatedElement : SysML::ConnectionUsage;
        :>> baseType = affectsSBOMEntryLinks meta SysML::Usage;
    }

    connection def DemonstratesAttackPath :> MemoRelationship {
        @MemoIdentity { :>> label = "Demonstrates attack path"; }
        end finding : SecurityFinding :>> source;
        end demonstratedPath : AttackPath :>> target;
    }
    abstract connection demonstratesAttackPathLinks : DemonstratesAttackPath[*];
    metadata def <demonstratesAttackPath> DemonstratesAttackPathMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::ConnectionDefinition;
        :> annotatedElement : SysML::ConnectionUsage;
        :>> baseType = demonstratesAttackPathLinks meta SysML::Usage;
    }

    connection def SupportsMitigationEffectiveness :> MemoRelationship {
        @MemoIdentity { :>> label = "Supports mitigation effectiveness"; }
        end supportingEvidence : MemoEvidence :>> source;
        end supportedMitigation : CyberMitigation :>> target;
    }
    abstract connection supportsMitigationEffectivenessLinks : SupportsMitigationEffectiveness[*];
    metadata def <supportsMitigationEffectiveness> SupportsMitigationEffectivenessMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::ConnectionDefinition;
        :> annotatedElement : SysML::ConnectionUsage;
        :>> baseType = supportsMitigationEffectivenessLinks meta SysML::Usage;
    }

    connection def ConditionsCyberElement :> MemoRelationship {
        @MemoIdentity { :>> label = "Conditions cyber element"; }
        end governingAssumption : CybersecurityAssumption :>> source;
        end conditionedElement :>> target;
    }
    abstract connection conditionsCyberElementLinks : ConditionsCyberElement[*];
    metadata def <conditionsCyberElement> ConditionsCyberElementMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::ConnectionDefinition;
        :> annotatedElement : SysML::ConnectionUsage;
        :>> baseType = conditionsCyberElementLinks meta SysML::Usage;
    }

    // ── Facts an assessment reads, based on SPECTRA 1.0 beta 1 ──────
    enum def SpectraDataClassificationKind {
        enum publicData;
        enum internalData;
        enum confidentialData;
        enum protectedHealthInformation;
    }

    // What a security assessment has to know about information on the move,
    // stated on the flow, connection or interface that moves it, or on the
    // definition that types it. What moves, between which parts, over which
    // protocol is already there. Left unset while not known: unset is not the
    // same as no. Where a flow and its interface both state a fact, the flow's
    // is the one that holds for what it carries.
    metadata def SpectraFlowAssertion {
        :> annotatedElement : SysML::FlowUsage;
        :> annotatedElement : SysML::ConnectionUsage;
        :> annotatedElement : SysML::FlowDefinition;
        :> annotatedElement : SysML::ConnectionDefinition;
        attribute dataClassification : SpectraDataClassificationKind[0..1];
        attribute encryptedInTransit : Boolean[0..1];
        attribute authenticated : Boolean[0..1];
    }

    connection def MonitorsSBOMEntry :> MemoRelationship {
        @MemoIdentity { :>> label = "Monitors SBOM entry"; }
        end postmarketProcess : PostmarketProcess :>> source;
        end monitoredComponent : SBOMEntry :>> target;
    }
    abstract connection monitorsSBOMEntryLinks : MonitorsSBOMEntry[*];
    metadata def <monitorsSBOMEntry> MonitorsSBOMEntryMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::ConnectionDefinition;
        :> annotatedElement : SysML::ConnectionUsage;
        :>> baseType = monitorsSBOMEntryLinks meta SysML::Usage;
    }

    // The ends are the basic types, so that a risk of safety can lead to a security requirement too, and any
    // connector, flow or port can cross a boundary.
    connection def DerivesCyberRequirement :> MemoRelationship {
        @MemoIdentity { :>> label = "Derives cyber requirement"; }
        attribute :>> isTrace = true;
        end sourceThreatOrRisk : RequirementDriver :>> source;
        end targetRequirement : MemoRequirementElement :>> target;
    }
    abstract connection derivesCyberRequirementLinks : DerivesCyberRequirement[*];
    metadata def <derivesCyberRequirement> DerivesCyberRequirementMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::ConnectionDefinition;
        :> annotatedElement : SysML::ConnectionUsage;
        :>> baseType = derivesCyberRequirementLinks meta SysML::Usage;
    }
    connection def CrossesTrustBoundary :> MemoRelationship {
        @MemoIdentity { :>> label = "Crosses trust boundary"; }
        attribute crossingKind : InterfaceKind;
        end boundary :>> source;
        end crossingItem :>> target;
    }
    abstract connection crossesTrustBoundaryLinks : CrossesTrustBoundary[*];
    metadata def <crossesTrustBoundary> CrossesTrustBoundaryMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::ConnectionDefinition;
        :> annotatedElement : SysML::ConnectionUsage;
        :>> baseType = crossesTrustBoundaryLinks meta SysML::Usage;
    }
}
