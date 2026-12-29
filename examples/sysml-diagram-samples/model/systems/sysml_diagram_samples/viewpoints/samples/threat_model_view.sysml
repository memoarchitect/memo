package memo_examples_sysml_diagram_samples_samples_threat_model_view {
    private import memo::*;
    // Threat model sample: what is worth protecting, how it can be reached, who
    // would try, the weakness they would use, and what stops them.
    private import ScalarValues::*;


    part firmwareImage : CybersecurityAsset {
        @MemoIdentity { :>> label = "Firmware image"; }
        attribute :>> assetKind = AssetKind::software;
        attribute :>> integrityNeed = SecurityNeedKind::high;
    }
    part updatePort : AttackSurface {
        @MemoIdentity { :>> label = "Update port"; }
        attribute :>> entryPointKind = InterfaceKind::network;
        attribute :>> wireless = false;
    }
    part tamperedUpdate : Threat {
        @MemoIdentity { :>> label = "Tampered update"; }
        attribute :>> threatCategory = ThreatCategoryKind::tampering;
    }
    part remoteAttacker : ThreatActor {
        @MemoIdentity { :>> label = "Remote attacker"; }
        attribute :>> threatActorKind = ThreatActorKind::cybercriminal;
        attribute :>> accessMode = ThreatAccessKind::network;
    }
    item unsignedImage : Vulnerability {
        @MemoIdentity { :>> label = "Image accepted unsigned"; }
        attribute :>> weakness = "The updater does not check who made the image.";
    }
    part signatureCheck : CyberMitigation {
        @MemoIdentity { :>> label = "Signature check"; }
        attribute :>> cyberControlKind = CyberControlKind::integrityProtection;
    }

    connection : ThreatenedBy connect firmwareImage to tamperedUpdate;
    connection : ExposesAsset connect updatePort to firmwareImage;
    connection : AttributedToThreatActor connect tamperedUpdate to remoteAttacker;
    connection : Exploits connect tamperedUpdate to unsignedImage;
    connection : Mitigates connect signatureCheck to tamperedUpdate;
}
