package memo_artifacts_configuration_management {
    private import Metaobjects::SemanticMetadata;
    private import ScalarValues::*;
    private import memo_core_relationships::*;   // MemoRelationship

    private import memo_core_common::*;
    private import memo_core_enumerations::*;
    private import memo_artifacts_core::*;

    part def ChangeRequest :> MemoPart {
        @MemoIdentity { :>> label = "Change request"; }
        attribute changeType : ChangeTypeKind;
        attribute impactAssessment : String;
        attribute approvalStatus : String;
        // The release a change affects is `#AffectsRelease dependency from <request> to <record>;`
        // (below), not a string naming a baseline.
    }

    part def ConfigurationItem :> MemoPart {
        @MemoIdentity { :>> label = "Configuration item"; }
        // No version and no baseline: both belong to a release of the item, not
        // to the item. A `ReleaseRecord` whose `#ReleaseOf` is this item
        // carries them.
        attribute controlLevel : String;
    }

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
    part def ReleaseRecord :> MemoPart {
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

    // ── Design history: the list of documents, and the documents ────
    //
    // A document is held as its definition and its revisions, as a SOUP item is. The definition says the document
    // is expected: its number, title and kind. It names no revision and holds no content, so a design history lists
    // a document whether or not MEMO holds it. Each revision is the document itself, as approved.
    //
    //   part docRiskPlan : DocumentDefinition {
    //       @MemoIdentity { :>> label = "Risk management plan"; }
    //       attribute :>> documentNumber = "DOC-1001";
    //   }
    //   #InDesignHistoryOf dependency from docRiskPlan to PumpSystem;
    //
    //   part docRiskPlan_B : DocumentRevision {
    //       attribute :>> revision = "B"; attribute :>> uri = "https://plm.example/DOC-1001/B";
    //   }
    //   #ReleaseOf dependency from docRiskPlan_B to docRiskPlan;
    //   #Contains dependency from relPumpD to docRiskPlan_B;
    //
    // The design history of relPumpD is then every document in the design history of PumpSystem, each at the
    // revision relPumpD contains.
    // Canonical configuration-managed document authority: DocumentDefinition + DocumentRevision
    // hold the document list of a release (`#InDesignHistoryOf`, `#ReleaseOf`, `#Contains`).
    // Specializes MemoArtifact (which specializes MemoPart) so `TracesToDocument` and clause
    // claims can point directly at a DocumentDefinition without duplicating ControlledArtifact.
    part def DocumentDefinition :> MemoArtifact {
        @MemoIdentity { :>> label = "Document definition"; }
        // The number the document is controlled under, in whichever system controls it.
        attribute documentNumber : String[0..1];
        attribute documentKind : ArtifactKind[0..1];
        // What MEMO builds the document from: a document template, or a document written in the project. Left out
        // for a document that is written and held elsewhere.
        attribute templateId : String[0..1];
        // Default author or owner of the document.
        attribute author : String[0..1];
    }
    part def DocumentRevision :> ReleaseRecord {
        @MemoIdentity { :>> label = "Document revision"; }
        // Where the approved document is held.
        attribute uri : String[0..1];
        // Author of this revision.
        attribute author : String[0..1];
        // Handling or confidentiality notice override for this revision.
        attribute confidentiality : String[0..1];
    }
    metadata def InDesignHistoryOf :> MemoTypedDependency {
        doc /* `#InDesignHistoryOf dependency from <document definition> to <system>;` The design history of each release of this system has the document. One definition can be in the design history of several systems. */
        @MemoIdentity { :>> label = "In design history of"; }
    }

    metadata def ReleaseOf :> MemoTypedDependency {
        doc /* `#ReleaseOf dependency from <record> to <item definition>;` The record is a release of this item. One record, one item. A SOUP item is a part, because the requirements and failure modes it carries cannot end at a definition, so a record of a SOUP version names that part. */
        @MemoIdentity { :>> label = "Release of"; }
    }
    metadata def CallsVersion :> MemoTypedDependency {
        doc /* `#CallsVersion dependency from <API call> to <SOUP version>, <SOUP version>;` The call uses the API of these versions of a SOUP item. */
        @MemoIdentity { :>> label = "Calls version"; }
    }
    metadata def Contains :> MemoTypedDependency {
        doc /* `#Contains dependency from <record> to <record>, <record>;` The release pins these releases: a system of systems version its systems, a system release its components, SOUP versions and document revisions. */
        @MemoIdentity { :>> label = "Contains"; }
    }
    metadata def Implements :> MemoTypedDependency {
        doc /* `#Implements dependency from <record> to <interface record>;` The release implements this revision of an interface. */
        @MemoIdentity { :>> label = "Implements"; }
    }
    metadata def VerifiedByCase :> MemoTypedDependency {
        doc /* `#VerifiedByCase dependency from <record> to <verification case>;` The case that verified, or for a system of systems version validated, this release. `verifiedBy` is taken by the native relation from a requirement to its case. */
        @MemoIdentity { :>> label = "Verified by case"; }
    }
    metadata def AffectsRelease :> MemoTypedDependency {
        doc /* `#AffectsRelease dependency from <change request or defect> to <record>;` The release a change request is raised against, or a defect (a failure cause) is present in. */
        @MemoIdentity { :>> label = "Affects release"; }
    }

    // A regulated device is one approval in one jurisdiction: the thing a
    // regulator is asked to clear. It is not an item and not a release: it
    // COVERS the system releases the approval names, so two markets can ship
    // different releases of one system, each with its own design history and
    // risk file.
    //
    //   part deviceFda : RegulatedDevice {
    //       attribute :>> jurisdiction = RegulatoryRegimeKind::FDA_510k;
    //       attribute :>> submissionId = "K123456";
    //   }
    //   #Covers dependency from deviceFda to relPumpD;
    //
    // The jurisdiction is a `RegulatoryRegimeKind`, the same enum the standards
    // library and the document templates (`required_for`) are written against,
    // so a device selects the standards it must meet and the documents it must
    // have. `ModelMethodBinding.regulatoryRegime` states one regime set for a
    // whole model and is read only when the model declares no device.
    //
    // The device's other two links, both typed dependencies like `Covers`:
    //
    //   #IntendedUseOf dependency from pumpIntendedUse to deviceFda;
    //   #UsedWith dependency from deviceFda to deviceInfusionSet;
    //
    // `IntendedUseOf` runs from the intended use (a `requirement def`,
    // `IntendedUse`) to the device, as its name reads; a device can have one
    // per indication. `UsedWith` runs between regulated devices: the compatible
    // devices and accessories that are themselves approved. An accessory that
    // is not a device is not a target.
    part def RegulatedDevice :> MemoPart {
        @MemoIdentity { :>> label = "Regulated device"; }
        attribute jurisdiction : RegulatoryRegimeKind[1];
        attribute submissionId : String[0..1];
    }

    metadata def Covers :> MemoTypedDependency {
        doc /* `#Covers dependency from <device>, to <record>, <record>;` The approval covers these system releases. */
        @MemoIdentity { :>> label = "Covers"; }
    }
    metadata def ApprovalOf :> MemoTypedDependency {
        doc /* `#ApprovalOf dependency from <device> to <system>;` The regulated device is the approval for this system (or system of systems), before or alongside any release records it covers. */
        @MemoIdentity { :>> label = "Approval of"; }
    }
    metadata def IntendedUseOf :> MemoTypedDependency {
        doc /* `#IntendedUseOf dependency from <intended use> to <device>;` The intended use (a requirement) states what this device is for. */
        @MemoIdentity { :>> label = "Intended use of"; }
    }
    metadata def UsedWith :> MemoTypedDependency {
        doc /* `#UsedWith dependency from <device> to <device>, <device>;` The device is used with these regulated devices (compatible devices and approved accessories). */
        @MemoIdentity { :>> label = "Used with"; }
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

    // ── Relations owned by this package ─────────────────────────────
    // Moved out of memo_core_relationships: their ends are typed against
    // types declared here, and core must not depend on a domain package.
    connection def Changes :> MemoRelationship {
        @MemoIdentity { :>> label = "Changes"; }
        end changeRequest : ChangeRequest :>> source;
        end changedElement : MemoPart :>> target;
    }
    abstract connection changesLinks : Changes[*];
    metadata def <changes> ChangesMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::ConnectionDefinition;
        :> annotatedElement : SysML::ConnectionUsage;
        :>> baseType = changesLinks meta SysML::Usage;
    }
}
