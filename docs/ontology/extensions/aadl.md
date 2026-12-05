# AADL extension

<!-- layer-element-overview:start -->
[![All definitions in the aadl extension, grouped by purpose, with their SysML kinds and parent types.](../../assets/ontology/elements-extension-aadl.svg){ .memo-presentation-graphic }](../../assets/ontology/elements-extension-aadl.svg)

[How to read the diagrams](../foundations/index.md#how-to-read-the-figures). Dashed cards show parent types defined outside the group. Each card names its direct parents.

[Open the diagram](../../assets/ontology/elements-extension-aadl.svg) · [Download the editable diagrams](../../assets/ontology/extension-element-overviews.drawio)
<!-- layer-element-overview:end -->

<!-- element-reference:start -->
## Element reference

### Processes, threads and partitions

| Element | Description | Declaration |
| --- | --- | --- |
| <span id="aadlprocess"></span>[`AadlProcess`](#aadlprocess) | A runtime process with an explicit statement of whether its address space is isolated. | [API](../../sysml-api/extensions/aadl/src/runtime/memo_aadl_runtime.md#aadlprocess) |
| <span id="aadlthread"></span>[`AadlThread`](#aadlthread) | A schedulable thread. The owningProcessName field names the process in which it runs. | [API](../../sysml-api/extensions/aadl/src/runtime/memo_aadl_runtime.md#aadlthread) |
| <span id="aadlvirtualprocessor"></span>[`AadlVirtualProcessor`](#aadlvirtualprocessor) | A scheduled partition with a time budget and a stated isolation mechanism. | [API](../../sysml-api/extensions/aadl/src/runtime/memo_aadl_runtime.md#aadlvirtualprocessor) |

The [SysML reference](../../sysml-api/index.md) lists each definition’s direct and inherited features, including its parent types.
<!-- element-reference:end -->

Use the AADL extension when the software design distinguishes processes, threads and scheduled partitions using AADL categories. Its three runtime definitions specialize SoftwareComponent. It also supplies CorrespondenceRule records that map MEMO types and properties to AADL names. These records describe the mapping; they do not export or execute an AADL model.

## Import the extension

Use the public package `memo_extension_aadl`. Its source is in `extensions/aadl/src/`. Make the base ontology and this source available to your SysML compiler. It declares no dependency on another extension.

## Describe runtime execution

Choose `AadlProcess` for the address-space boundary. Set `addressSpaceIsolated` to record whether the runtime enforces memory protection. Choose `AadlThread` for a schedulable thread and set `owningProcessName` to the containing process's name. That field is a string, not a typed connection to a process.

Use `AadlVirtualProcessor` for a scheduled partition. `partitionBudget` is a duration value. `isolationMechanism` describes what enforces the partition. Timing properties such as period, deadline and worst-case execution time are inherited from `SoftwareComponent`.

```sysml
package partitioned_runtime {
    public import memo_extension_aadl::*;
    part acquisitionProcess : AadlProcess {
        attribute :>> addressSpaceIsolated = true;
    }
    part samplingThread : AadlThread {
        attribute :>> owningProcessName = "acquisitionProcess";
    }
}
```

This records the process and thread categories and the thread's process name. It does not establish a native containment relationship or prove isolation.

## Read the correspondence profile

The profile maps runtime families, physical resources, ports and timing properties to AADL terms. For example, `ProcessingNode` maps to processor, and `SoftwareComponent.periodMs` maps to Period. Read the [correspondence records](../../sysml-api/extensions/aadl/src/correspondence/memo_aadl_correspondence.md) for the complete mapping and its stated boundaries. Some AADL categories and MEMO assurance definitions have no counterpart.
