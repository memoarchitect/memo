package memo_artifacts_configuration_management_implementation {
    private import Metaobjects::SemanticMetadata;
    private import ScalarValues::*;
    private import memo_core_relationships::*;   // MemoRelationship
    private import memo_core_common::*;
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
    metadata def Implements :> MemoTypedDependency {
        doc /* `#Implements dependency from <record> to <interface record>;` The release implements this revision of an interface. */
        @MemoIdentity { :>> label = "Implements"; }
    }

    // A project is a change set in an iteration: the work that produces
    // releases. It holds a link to where the work is tracked and nothing else;
    // the merge request is the approval. It FEEDS the release records it
    // contributes to, and a variant records the project that introduced it, so
    // "which work gave us this option, and which releases did it reach" is two
    // links.
    //
    //   part prjIrrigatedTip : Project { attribute :>> trackerLink = "https://tracker.example/PRJ-12"; }
    //   #Feeds dependency from prjIrrigatedTip to relGeneratorEu, relGeneratorUs;
    //   #IntroducedBy dependency from outputStage::usOutput to prjIrrigatedTip;
    part def Project :> MemoPart {
        @MemoIdentity { :>> label = "Project"; }
        attribute trackerLink : String[0..1];
    }

    metadata def Feeds :> MemoTypedDependency {
        doc /* `#Feeds dependency from <project> to <record>, <record>;` The project's work is in these releases. */
        @MemoIdentity { :>> label = "Feeds"; }
    }
    metadata def IntroducedBy :> MemoTypedDependency {
        doc /* `#IntroducedBy dependency from <variant> to <project>;` The project that introduced this variant. */
        @MemoIdentity { :>> label = "Introduced by"; }
    }
}
