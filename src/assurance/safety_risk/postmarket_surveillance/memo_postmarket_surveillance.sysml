package memo_assurance_safety_risk_postmarket_surveillance {
    private import Metaobjects::SemanticMetadata;
    private import ScalarValues::*;
    private import memo_core_relationships::*;   // MemoRelationship

    private import memo_core_common::*;

    part def PostMarketSurveillance :> MemoPart {
        @MemoIdentity { :>> label = "Post market surveillance"; }
        attribute surveillanceKind : String;
        attribute dataSource : String;
        attribute reportingObligation : String;
        attribute dateDetected : String[0..1];
        attribute trendSummary : String[0..1];
        attribute riskFileImpact : String[0..1];
        attribute followUpAction : String[0..1];
    }

    // ── Relations owned by this package ─────────────────────────────
    // Moved out of memo_core_relationships: their ends are typed against
    // types declared here, and core must not depend on a domain package.
    connection def FeedsBackTo :> MemoRelationship {
        @MemoIdentity { :>> label = "Feeds back to"; }
        end feedbackItem : PostMarketSurveillance :>> source;
        end designElement : MemoPart :>> target;
    }
    abstract connection feedsBackToLinks : FeedsBackTo[*];
    metadata def <feedsBackTo> FeedsBackToMetadata :> SemanticMetadata {
        :> annotatedElement : SysML::ConnectionDefinition;
        :> annotatedElement : SysML::ConnectionUsage;
        :>> baseType = feedsBackToLinks meta SysML::Usage;
    }
}
