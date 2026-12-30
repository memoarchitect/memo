package memo_artifacts_configuration_management_implementation {
    private import Metaobjects::SemanticMetadata;
    private import ScalarValues::*;
    private import memo_core_relationships::*;   // MemoRelationship
    private import memo_core_elements::*;
    private import memo_artifacts_core::*;
    private import memo_artifacts_configuration_management_core::*;

    // One version of a SOUP item, as its supplier released it. `revision` is the supplier's version. It is a
    // release record, so it is `#ReleaseOf` its item and a product release `#Contains` it like any other.
    //
    //   part tlsLibrary_3_0 : SOUPVersion { attribute :>> revision = "3.0"; }
    //   #ReleaseOf dependency from tlsLibrary_3_0 to tlsLibrary;
    //   #Contains dependency from pumpRelease to tlsLibrary_3_0;
    //
    // What does not change from version to version (supplier, license) is on the item, `SOUPSoftwareModule`.
    part def SOUPVersion :> ReleaseRecord {
        @MemoIdentity { :>> label = "SOUP version"; }
        // The hash of the package as received.
        attribute checksum : String[0..1];
        // The result of evaluating the supplier's anomaly list for this version.
        attribute knownAnomalies : String[0..1];
    }
    metadata def CallsVersion :> MemoTypedDependency {
        doc /* `#CallsVersion dependency from <API call> to <SOUP version>, <SOUP version>;` The call uses the API of these versions of a SOUP item. */
        @MemoIdentity { :>> label = "Calls version"; }
    }
}
