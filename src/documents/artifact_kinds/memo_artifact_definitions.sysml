package memo_artifacts_definitions {
    private import ScalarValues::*;

    private import memo_core_common::*;
    private import memo_core_enumerations_core::*;

    part def ArtifactKindDef specializes MemoPart {
        @MemoIdentity { :>> label = "Artifact kind def"; }
        attribute documentTitle : String;
        attribute regulatoryRef : String;
        attribute artifactKind : ArtifactKind;
    }
}
