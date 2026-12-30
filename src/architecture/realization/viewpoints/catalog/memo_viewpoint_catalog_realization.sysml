package memo_viewpoints_catalog_realization {
    private import ScalarValues::*;
    private import memo_core_elements::*;
    private import memo_core_enumerations_core::*;
    private import memo_viewpoints_definitions_diagrams::*;

    viewpoint vpPhysicalArchitecture : MemoViewpoint {
        @MemoIdentity { :>> providedId = "VP-CAT-014"; :>> label = "Physical architecture"; }
        attribute :>> purpose = "Mechanical, fluidic, optical, and other physical realization.";
        attribute :>> defaultViewKind = DiagramViewKind::general;
    }
    viewpoint vpDeviceComposition : MemoViewpoint {
        @MemoIdentity { :>> providedId = "VP-CAT-015"; :>> label = "Device composition"; }
        attribute :>> purpose = "Device definitions, instances, accessories, and consumables.";
        attribute :>> defaultViewKind = DiagramViewKind::browser;
    }
    viewpoint vpNetworkDeployment : MemoViewpoint {
        @MemoIdentity { :>> providedId = "VP-CAT-016"; :>> label = "Network deployment"; }
        attribute :>> purpose = "Deployment units on processing nodes and network topology.";
        attribute :>> defaultViewKind = DiagramViewKind::interconnection;
    }
}
