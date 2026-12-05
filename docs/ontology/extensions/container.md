# Containers extension

<!-- layer-element-overview:start -->
[![All definitions in the container extension, grouped by purpose, with their SysML kinds and parent types.](../../assets/ontology/elements-extension-container.svg){ .memo-presentation-graphic }](../../assets/ontology/elements-extension-container.svg)

[How to read the diagrams](../foundations/index.md#how-to-read-the-figures). Dashed cards show parent types defined outside the group. Each card names its direct parents.

[Open the diagram](../../assets/ontology/elements-extension-container.svg) · [Download the editable diagrams](../../assets/ontology/extension-element-overviews.drawio)
<!-- layer-element-overview:end -->

<!-- element-reference:start -->
## Element reference

### Images and execution environments

| Element | Description | Declaration |
| --- | --- | --- |
| <span id="containerimage"></span>[`ContainerImage`](#containerimage) | A built container image identified by its image reference, registry, digest and base image. | [API](../../sysml-api/extensions/container/src/container_extension.md#containerimage) |
| <span id="containerruntime"></span>[`ContainerRuntime`](#containerruntime) | The runtime environment that executes containers, including its engine and orchestration platform. | [API](../../sysml-api/extensions/container/src/container_extension.md#containerruntime) |

The [SysML reference](../../sysml-api/index.md) lists each definition’s direct and inherited features, including its parent types.
<!-- element-reference:end -->

Use the Container extension to describe a built container image and the environment that runs it. Keep the image separate from the runtime: the image is the deployable artifact, while the runtime is an execution environment provided by a processing node.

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
