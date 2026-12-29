package memo_examples_sysml_diagram_samples_samples_risk_view {
    private import memo::*;
    // Risk sample: from cause through hazard and hazardous situation to harm,
    // with the control that breaks the chain and the requirement it leads to.
    private import ScalarValues::*;


    item cStuckRelay : HazardCause { @MemoIdentity { :>> label = "Relay contact welds shut"; } }
    item hzHotSurface : Hazard {
        @MemoIdentity { :>> label = "Hot surface"; }
        attribute :>> hazardType = HazardTypeKind::energyExposure;
        attribute :>> severity = SeverityKind::serious;
    }
    item hsTouch : HazardousSituation {
        @MemoIdentity { :>> label = "Hand on the plate while it is hot"; }
        attribute :>> probabilityOfOccurrence = ProbabilityKind::remote;
    }
    item hmBurn : Harm {
        @MemoIdentity { :>> label = "Burn"; }
        attribute :>> severity = SeverityKind::serious;
    }
    part rcThermalFuse : RiskControlMeasure {
        @MemoIdentity { :>> label = "Thermal fuse"; }
        attribute :>> controlKind = RiskControlKind::protectiveMeasure;
        attribute :>> implementationKind = RiskControlImplementationKind::hardwareDesign;
    }
    part rcHotLamp : RiskControlMeasure {
        @MemoIdentity { :>> label = "Hot-surface lamp"; }
        attribute :>> controlKind = RiskControlKind::informationForSafety;
        attribute :>> implementationKind = RiskControlImplementationKind::labeling;
    }

    connection : Causes connect cStuckRelay to hzHotSurface;
    connection : TracesRisk connect hzHotSurface to hsTouch;
    connection : LeadsToHarm connect hsTouch to hmBurn;
    connection : Mitigates connect rcThermalFuse to hzHotSurface;
    connection : Mitigates connect rcHotLamp to hsTouch;
}
