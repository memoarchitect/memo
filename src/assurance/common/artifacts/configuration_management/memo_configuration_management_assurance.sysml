package memo_artifacts_configuration_management_assurance {
    private import Metaobjects::SemanticMetadata;
    private import ScalarValues::*;
    private import memo_core_relationships::*;   // MemoRelationship
    private import memo_core_common::*;
    private import memo_core_enumerations_documents::*;
    private import memo_core_enumerations_assurance::*;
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
