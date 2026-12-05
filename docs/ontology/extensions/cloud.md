# Cloud extension

<!-- layer-element-overview:start -->
[![All definitions in the cloud extension, grouped by purpose, with their SysML kinds and parent types.](../../assets/ontology/elements-extension-cloud.svg){ .memo-presentation-graphic }](../../assets/ontology/elements-extension-cloud.svg)

[How to read the diagrams](../foundations/index.md#how-to-read-the-figures). Dashed cards show parent types defined outside the group. Each card names its direct parents.

[Open the diagram](../../assets/ontology/elements-extension-cloud.svg) · [Download the editable diagrams](../../assets/ontology/extension-element-overviews.drawio)
<!-- layer-element-overview:end -->

<!-- element-reference:start -->
## Element reference

### Services and stores

| Element | Description | Declaration |
| --- | --- | --- |
| <span id="cloudservice"></span>[`CloudService`](#cloudservice) | A network service with a service contract and a mechanism by which callers find it. | [API](../../sysml-api/extensions/cloud/src/cloud_extension.md#cloudservice) |
| <span id="clouddatastore"></span>[`CloudDataStore`](#clouddatastore) | A managed data store with a storage category and a record retention policy. | [API](../../sysml-api/extensions/cloud/src/cloud_extension.md#clouddatastore) |

### Storage categories

| Element | Description | Declaration |
| --- | --- | --- |
| <span id="cloudstoragekind"></span>[`CloudStorageKind`](#cloudstoragekind) | The storage categories relational, document, keyValue, objectStore, timeSeries and blockVolume. | [API](../../sysml-api/extensions/cloud/src/cloud_extension.md#cloudstoragekind) |

The [SysML reference](../../sysml-api/index.md) lists each definition’s direct and inherited features, including its parent types.
<!-- element-reference:end -->

Use the Cloud extension for software components delivered as network services or managed data stores. It adds the service contract, service discovery, storage category and retention policy to the base software component definitions.

## Import the extension

Use the public package `memo_extension_cloud`. Its source is in `extensions/cloud/src/`. Make the base ontology and this source available to your SysML compiler. It declares no dependency on another extension.

## Describe a service or data store

For a `CloudService`, set `serviceContract` to describe the externally visible protocol, endpoint, requests and responses. Set `discoveryMechanism` to describe how callers locate it. For a `CloudDataStore`, choose `storageKind` and state how long records are kept in `retentionPolicy`.

```sysml
package hosted_records {
    public import memo_extension_cloud::*;
    part observations : CloudDataStore {
        attribute :>> storageKind = CloudStorageKind::document;
        attribute :>> retentionPolicy = "Keep observations for the approved retention period";
    }
}
```

The store remains a software component. Use the base [Implementation layer](../implementation.md) to describe its interfaces and software relationships. Use the [Realization layer](../realization.md) for deployment. The retention text records a policy; it does not enforce deletion or prove compliance.
