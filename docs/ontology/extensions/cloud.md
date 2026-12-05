# Cloud extension

Use the Cloud extension for software components delivered as network services or managed data stores. It adds the service contract, service discovery, storage category and retention policy to the base software component definitions.

## Elements added by this extension

### Values

| Definition | Parent | What it represents |
| --- | --- | --- |
| <span id="cloudstoragekind"></span>[`CloudStorageKind`](../../sysml-api/extensions/cloud/src/cloud_extension.md#cloudstoragekind) | Native SysML | The storage categories relational, document, keyValue, objectStore, timeSeries and blockVolume. |

### Parts

| Definition | Parent | What it represents |
| --- | --- | --- |
| <span id="cloudservice"></span>[`CloudService`](../../sysml-api/extensions/cloud/src/cloud_extension.md#cloudservice) | `SoftwareComponent` | A network service with a service contract and a mechanism by which callers find it. |
| <span id="clouddatastore"></span>[`CloudDataStore`](../../sysml-api/extensions/cloud/src/cloud_extension.md#clouddatastore) | `SoftwareComponent` | A managed data store with a storage category and a record retention policy. |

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
