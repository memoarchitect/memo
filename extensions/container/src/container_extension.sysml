// Containerized deployment (OCI). Technology-neutral across orchestrators, so
// a project that containerizes anything can include this module on its own;
// `memo_extension_ros` specializes both types rather than restating them.
//
// `imageReference` and `orchestrationPlatform` are on the types below, where
// they are unconditional, which is what makes them checkable.
package memo_extension_container {
    // The name the extension is shown by, in the sidebar and wherever Architect lists extensions.
    @memo_core_common::MemoIdentity { :>> label = "Containers"; }

    private import ScalarValues::*;
    private import memo_core_common::MemoIdentity;

    private import memo_architecture_realization_deployment::*;

    // The built artifact. `BuildsInto` (SoftwareModule -> SoftwareDeploymentUnit)
    // reaches it unchanged, which is the test that the base is factored
    // correctly: a whole packaging technology lands without touching a base
    // relation.
    part def ContainerImage specializes SoftwareDeploymentUnit {
        @MemoIdentity { :>> label = "Container image"; }
        // The pullable reference, e.g. "registry.example.com/screening:1.4.0".
        attribute imageReference : String;
        attribute registry : String;
        // The content digest. A tag can be re-pointed; a digest is what a
        // design history file can argue reproducibility from.
        attribute digest : String;
        attribute baseImage : String;
    }

    // The environment a node provides. `ProvidesEnvironment` (ProcessingNode
    // -> RuntimeEnvironment) reaches it unchanged.
    part def ContainerRuntime specializes RuntimeEnvironment {
        @MemoIdentity { :>> label = "Container runtime"; }
        // Kubernetes, Nomad, Docker Compose, systemd-nspawn, none.
        attribute orchestrationPlatform : String;
        // The engine below the orchestrator — containerd, CRI-O, Docker.
        attribute runtimeEngine : String;
    }
}
