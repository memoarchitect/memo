// Focused example: software-only medical device (SaMD, IMDRF N10/N12).
// There is deliberately no device-specific product record or physical layer.
// Deployment targets
// off-the-shelf infrastructure the manufacturer does not control.
package memo_examples_software_only_medical_device {
    private import memo::*;
    private import ScalarValues::*;
    private import ModelingMetadata::*;

    part def SoftwareOnlyMedicalDeviceSystem specializes memo_architecture_logical_structure::System {
        attribute :>> systemBoundaryDescription = "The software-only medical device: the system this example models, with the software and hardware that realize it.";
    }
    part softwareOnlyMedicalDevice : SoftwareOnlyMedicalDeviceSystem;
    part swScreeningApp : SoftwareSystem {
        @MemoIdentity { :>> providedId = "SMD-SW-001"; :>> label = "Screening application"; }
        attribute :>> safetyClass = SafetyClassKind::B;
    }
    allocation softwareLink : RealizedBy allocate softwareOnlyMedicalDevice to swScreeningApp;
    part algGrading : Algorithm {
        @MemoIdentity { :>> providedId = "SMD-ALG-001"; :>> label = "Retinopathy grading model"; }
        attribute :>> algorithmKind = "convolutional neural network, locked (non-adaptive)";
        attribute :>> clinicalPerformanceClaim = "sensitivity >= 87%, specificity >= 90% vs. reference standard";
    }
    part soupInference : OTSSoftwareModule {
        @MemoIdentity { :>> providedId = "SMD-SOUP-001"; :>> label = "Inference runtime library"; }
        attribute :>> supplier = "third-party OSS";
        attribute :>> safetyClass = SafetyClassKind::B;
    }
    part soupInference_1_14_0 : SOUPVersion {
        @MemoIdentity { :>> providedId = "SMD-SOUP-001-1.14.0"; :>> label = "Inference runtime library 1.14.0"; }
        attribute :>> revision = "1.14.0";
        attribute :>> knownAnomalies = "Illustrative: the supplier's published anomaly list was reviewed; none leads to a hazardous situation in this use.";
    }
    #ReleaseOf dependency from soupInference_1_14_0 to soupInference;
    part swGradingModule : SoftwareModule {
        @MemoIdentity { :>> providedId = "SMD-SW-002"; :>> label = "Grading module"; }
        attribute :>> responsibility = "Wraps the grading model behind the service API; owns input validation and result structuring.";
        attribute :>> safetyClass = SafetyClassKind::B;
    }
    dependency swGradingModule to soupInference;
    connection : DependsOnSoup connect component ::> swScreeningApp to soupItem ::> soupInference;

    part svcGrading : CloudService {
        @MemoIdentity { :>> providedId = "SMD-RT-001"; :>> label = "Grading service"; }
        attribute :>> serviceContract = "REST /grade: image in, structured finding out";
        attribute :>> discoveryMechanism = "DNS name behind the cluster ingress";
        attribute :>> updatePolicy = "blue/green rollout";
        attribute :>> rollbackPolicy = "previous validated version retained hot";
    }
    #refinement dependency svcGrading to swGradingModule;

    part duContainerImage : ContainerImage {
        @MemoIdentity { :>> providedId = "SMD-DU-001"; :>> label = "Screening service image"; }
        attribute :>> unitKind = "OCI container image";
        attribute :>> imageReference = "registry.example.com/screening-service:1.4.0";
        attribute :>> registry = "registry.example.com";
        attribute :>> digest = "sha256:8e41b02f9d13";
        attribute :>> baseImage = "distroless/static-debian12";
        attribute :>> integrityProtection = "image signature + SBOM attestation";
    }
    part nodeCloud : ProcessingNode {
        @MemoIdentity { :>> providedId = "SMD-HW-001"; :>> label = "Cloud compute node"; }
        attribute :>> nodeKind = ProcessingNodeKind::cloudServer;
        attribute :>> supportsContainerization = true;
        attribute :>> realTimeCapable = false;
    }
    part cloudContainerRuntime : ContainerRuntime {
        @MemoIdentity { :>> providedId = "SMD-RTE-001"; :>> label = "Managed Kubernetes runtime"; }
        attribute :>> environmentKind = "container runtime";
        attribute :>> orchestrationPlatform = "Kubernetes";
        attribute :>> runtimeEngine = "containerd";
    }
    part gradingContainer : Container {
        @MemoIdentity { :>> providedId = "SMD-RTE-002"; :>> label = "Grading service container"; }
        attribute :>> containerName = "screening-grading";
        attribute :>> userSpace = "Debian 12 distroless user space";
        attribute :>> isolationProfile = "seccomp + read-only rootfs";
        ref :>> image = duContainerImage;
    }
    allocation : PackagedIn allocate swGradingModule to duContainerImage;
    allocation duContainerImageDeployment : DeployedOn allocate duContainerImage to nodeCloud {
        attribute :>> deploymentKind = DeploymentKind::containerized;
    }
    allocation : RunsOn allocate cloudContainerRuntime to nodeCloud;
    allocation : RunsOn allocate gradingContainer to cloudContainerRuntime;
    allocation : RunsOn allocate svcGrading to gradingContainer;
    // Illustrative: authored for this example.
    requirement reqAuthoredSwGradingModule : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "SOMD-REQ-A01"; :>> label = "Grading module requirement"; }
        doc /* The software item GradingModule shall perform the function allocated to it in the software architecture. */
        attribute :>> status = ElementStatusKind::draft;
    }
    satisfy reqAuthoredSwGradingModule by swGradingModule;
    // Illustrative: authored for this example.
    requirement reqAuthoredSoupInference : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "SOMD-REQ-A02"; :>> label = "Inference runtime library requirement"; }
        doc /* The software item InferenceRuntimeLibrary shall perform the function allocated to it in the software architecture. */
        attribute :>> status = ElementStatusKind::draft;
    }
    satisfy reqAuthoredSoupInference by soupInference;
    // Illustrative: authored for this example.
    requirement needAuthoredSafeOperation : Need {
        attribute :>> needKind = NeedKind::'stakeholder';
        @MemoIdentity { :>> providedId = "SOMD-NEED-A01"; :>> label = "Safe operation"; }
        doc /* The device shall operate safely and as intended. */
        attribute :>> priority = "high";
    }
    connection : DerivesFrom connect needAuthoredSafeOperation to reqAuthoredSwGradingModule;
    connection : DerivesFrom connect needAuthoredSafeOperation to reqAuthoredSoupInference;
}
