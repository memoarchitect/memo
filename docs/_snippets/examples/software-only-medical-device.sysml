part swGradingModule : SoftwareModule {
    @MemoIdentity { :>> providedId = "SMD-SW-002"; :>> label = "Grading module"; }
    attribute :>> responsibility = "Wraps the grading model behind the service API; owns input validation and result structuring.";
    attribute :>> safetyClass = SafetyClassKind::B;
}

part soupInference : OTSSoftwareModule {
    @MemoIdentity { :>> providedId = "SMD-SOUP-001"; :>> label = "Inference runtime library"; }
    attribute :>> supplier = "third-party OSS";
    attribute :>> soupClassification = SOUPClassificationKind::classB;
    attribute :>> safetyClass = SafetyClassKind::B;
    attribute :>> version = "1.14.0";
    attribute :>> knownAnomalies = "Illustrative: the supplier's published anomaly list was reviewed; none leads to a hazardous situation in this use.";
}

part svcGrading : CloudService {
    @MemoIdentity { :>> providedId = "SMD-RT-001"; :>> label = "Grading service"; }
    attribute :>> serviceContract = "REST /grade: image in, structured finding out";
    attribute :>> discoveryMechanism = "DNS name behind the cluster ingress";
    attribute :>> updatePolicy = "blue/green rollout";
    attribute :>> rollbackPolicy = "previous validated version retained hot";
}

part duContainerImage : SoftwareDeploymentUnit {
    @MemoIdentity { :>> providedId = "SMD-DU-001"; :>> label = "Screening service image"; }
    attribute :>> unitKind = "OCI container image";
    attribute :>> integrityProtection = "image signature + SBOM attestation";
}

part nodeCloud : ProcessingNode {
    @MemoIdentity { :>> providedId = "SMD-HW-001"; :>> label = "Cloud compute node"; }
    attribute :>> nodeKind = ProcessingNodeKind::cloudServer;
    attribute :>> supportsContainerization = true;
    attribute :>> realTimeCapable = false;
}

dependency swGradingModule to soupInference;
#refinement dependency svcGrading to swGradingModule;
allocation : HostedBy allocate svcGrading to nodeCloud;
satisfy reqAuthoredSwGradingModule by swGradingModule;
satisfy reqAuthoredSoupInference by soupInference;
connection : DerivesFrom connect needAuthoredSafeOperation to reqAuthoredSwGradingModule;
connection : DerivesFrom connect needAuthoredSafeOperation to reqAuthoredSoupInference;
