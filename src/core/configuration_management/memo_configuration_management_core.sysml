package memo_artifacts_configuration_management_core {
    private import Metaobjects::SemanticMetadata;
    private import ScalarValues::*;
    private import memo_core_relationships::*;   // MemoRelationship

    private import memo_core_elements::*;

    // A release record is one release of one item: rev D and rev E of a part,
    // or its EU and its US release, are separate records, each with its own
    // part number and revision. The definition of the item is held once and
    // carries no revision. The record is an element with a status (inherited
    // from MemoPart: proposed, draft, ... released), so a release moves through
    // the lifecycle the way any element does.
    //
    //   part relPumpD : ReleaseRecord {
    //       :>> partNumber = "PN-1001"; :>> revision = "D"; :>> modelCommit = "9f2c...";
    //   }
    //   #ReleaseOf dependency from relPumpD to PumpSystem;
    //
    // `softwareVersion` and `codeTag` are for an item that is software; a record of anything else
    // leaves them out. The links are typed dependencies, because a record's item is a definition and
    // a `ref` cannot point at one: a Dependency's client and supplier are any element
    // (SysML-textual-bnf.kebnf:51-59), and the metadata prefix names the kind (`:52`).
    //
    // A release of a system of systems is the same record with a system of systems for its item. It
    // `#Contains` the records of the system releases it pins, and is the validated configuration:
    // `#VerifiedByCase` names the verification cases that validated it.
    part def ReleaseRecord :> MemoProductItem {
        @MemoIdentity { :>> label = "Release record"; }
        // Not given for a release the manufacturer did not make (`SOUPVersion`), or not numbered yet.
        attribute :>> partNumber : String[0..1];
        attribute :>> revision : String[1];
        attribute softwareVersion : String[0..1];
        attribute codeTag : String[0..1];
        // When the release was made, and when its supplier or manufacturer stops supporting it.
        attribute releaseDate : String[0..1];
        attribute endOfSupport : String[0..1];
        // The commit of the model this release was built from. A record cannot hold the hash of the
        // commit that adds it, so it is written after the commit it pins and is always found in a
        // folder that is not itself pinned (`sos/`). A planned release has none yet, and a `SOUPVersion` never has.
        attribute modelCommit : String[0..1];
    }

    metadata def ReleaseOf :> MemoTypedDependency {
        doc /* `#ReleaseOf dependency from <record> to <item definition>;` The record is a release of this item. One record, one item. A SOUP item is a part, because the requirements and failure modes it carries cannot end at a definition, so a record of a SOUP version names that part. */
        @MemoIdentity { :>> label = "Release of"; }
    }
    metadata def Contains :> MemoTypedDependency {
        doc /* `#Contains dependency from <record> to <record>, <record>;` The release pins these releases: a system of systems version its systems, a system release its components, SOUP versions and document revisions. */
        @MemoIdentity { :>> label = "Contains"; }
    }
}
