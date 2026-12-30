package memo_core_enumerations_cybersecurity {
    private import ScalarValues::*;

    enum def CyberControlKind {
        enum prevent;
        enum detect;
        enum respond;
        enum recover;
        enum hardening;
        enum monitoring;
        enum authentication;
        enum authorization;
        enum encryption;
        enum integrityProtection;
        enum audit;
        enum updateMechanism;
    }
    enum def AssetKind {
        enum data;
        enum credential;
        enum configuration;
        enum software;
        enum hardware;
        enum networkConnection;
        enum auditRecord;
        enum safetyCriticalFunction;
    }
    // How much an asset needs confidentiality, integrity or availability
    // protection. A rating, not prose, so assets can be compared and a rule
    // can select the ones whose integrity need is high.
    enum def SecurityNeedKind {
        enum low;
        enum medium;
        enum high;
        enum veryHigh;
    }

    // ── Product-security and threat-intelligence extensions ─────────
    // The first six are STRIDE. `privacyLoss` and `supplyChain` are MEMO's own.
    enum def ThreatCategoryKind {
        enum spoofing;
        enum tampering;
        enum repudiation;
        enum informationDisclosure;
        enum denialOfService;
        enum elevationOfPrivilege;
        enum privacyLoss;
        enum supplyChain;
    }
}
