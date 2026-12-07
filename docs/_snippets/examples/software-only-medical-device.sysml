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

part duContainerImage : ContainerImage {
    @MemoIdentity { :>> providedId = "SMD-DU-001"; :>> label = "Screening service image"; }
    attribute :>> unitKind = "OCI container image";
    attribute :>> imageReference = "registry.example.com/screening-service:1.4.0";
    attribute :>> registry = "registry.example.com";
    attribute :>> digest = "sha256:8e41b02f9d13";
    attribute :>> baseImage = "distroless/static-debian12";
    attribute :>> integrityProtection = "image signature + SBOM attestation";
}

part gradingContainer : Container {
    @MemoIdentity { :>> providedId = "SMD-RTE-002"; :>> label = "Grading service container"; }
    attribute :>> containerName = "screening-grading";
    attribute :>> userSpace = "Debian 12 distroless user space";
    attribute :>> isolationProfile = "seccomp + read-only rootfs";
    ref :>> image = duContainerImage;
}

part cloudContainerRuntime : ContainerRuntime {
    @MemoIdentity { :>> providedId = "SMD-RTE-001"; :>> label = "Managed Kubernetes runtime"; }
    attribute :>> environmentKind = "container runtime";
    attribute :>> orchestrationPlatform = "Kubernetes";
    attribute :>> runtimeEngine = "containerd";
}

part nodeCloud : ProcessingNode {
    @MemoIdentity { :>> providedId = "SMD-HW-001"; :>> label = "Cloud compute node"; }
    attribute :>> nodeKind = ProcessingNodeKind::cloudServer;
    attribute :>> supportsContainerization = true;
    attribute :>> realTimeCapable = false;
}

dependency swGradingModule to soupInference;
#refinement dependency svcGrading to swGradingModule;
allocation : BuildsInto allocate swGradingModule to duContainerImage;
allocation : DeployedOn allocate cloudContainerRuntime to nodeCloud;
allocation : DeployedOn allocate gradingContainer to cloudContainerRuntime;
allocation : DeployedOn allocate svcGrading to gradingContainer;
satisfy reqAuthoredSwGradingModule by swGradingModule;
satisfy reqAuthoredSoupInference by soupInference;
connection : DerivesFrom connect needAuthoredSafeOperation to reqAuthoredSwGradingModule;
connection : DerivesFrom connect needAuthoredSafeOperation to reqAuthoredSoupInference;
