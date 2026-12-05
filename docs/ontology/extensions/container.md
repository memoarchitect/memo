# Containers extension

Use the Container extension to describe a built container image and the environment that runs it. Keep the image separate from the runtime: the image is the deployable artifact, while the runtime is an execution environment provided by a processing node.

## Elements added by this extension

### Parts

| Definition | Parent | What it represents |
| --- | --- | --- |
| <span id="containerimage"></span>[`ContainerImage`](../../sysml-api/extensions/container/src/container_extension.md#containerimage) | `SoftwareDeploymentUnit` | A built container image identified by its image reference, registry, digest and base image. |
| <span id="containerruntime"></span>[`ContainerRuntime`](../../sysml-api/extensions/container/src/container_extension.md#containerruntime) | `RuntimeEnvironment` | The runtime environment that executes containers, including its engine and orchestration platform. |

## Import the extension

Use the public package `memo_extension_container`. Its source is in `extensions/container/src/`. Make the base ontology and this source available to your SysML compiler. It declares no dependency on another extension.

## Separate the artifact from its execution environment

Set `ContainerImage.imageReference` to the image location and `registry` to the registry name. Record `digest` to identify the exact image content, because a tag can be reassigned. `baseImage` identifies the image on which the build depends.

Set `ContainerRuntime.runtimeEngine` to the engine that executes containers and `orchestrationPlatform` to the system that manages them.

```sysml
package packaged_service {
    public import memo_extension_container::*;
    part serviceImage : ContainerImage {
        attribute :>> imageReference = "registry.example.com/monitoring:1.0";
        attribute :>> registry = "registry.example.com";
    }
    part executionEnvironment : ContainerRuntime {
        attribute :>> runtimeEngine = "containerd";
        attribute :>> orchestrationPlatform = "Kubernetes";
    }
}
```

This declares an image and an environment. The [Realization layer](../realization.md) supplies their deployment relationships: `BuildsInto` connects a software module to the image, `DeploysTo` connects the image to a processing node, and `ProvidesEnvironment` connects the node to the runtime. Declaring both parts alone does not connect them.
