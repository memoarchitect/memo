package memo_artifacts_configuration_management_documents {
    private import Metaobjects::SemanticMetadata;
    private import ScalarValues::*;
    private import memo_core_relationships::*;   // MemoRelationship
    private import memo_core_elements::*;
    private import memo_core_enumerations_core::*;
    private import memo_artifacts_core::*;
    private import memo_artifacts_configuration_management_core::*;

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
}
