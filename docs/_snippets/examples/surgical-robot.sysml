part chMotionMonitor : LogicalComponent {
    @MemoIdentity { :>> providedId = "SR-LC-002"; :>> label = "Motion monitor channel"; }
    attribute :>> channelRole = ChannelRoleKind::monitor;
    attribute :>> diversityBasis = "independent encoder set and diverse processor family";
}

part chMotionPrimary : LogicalComponent {
    @MemoIdentity { :>> providedId = "SR-LC-001"; :>> label = "Motion control channel"; }
    attribute :>> channelRole = ChannelRoleKind::primary;
}

part actJointDrive : Actuator {
    @MemoIdentity { :>> providedId = "SR-HW-001"; :>> label = "Joint drive actuator"; }
    attribute :>> patientContact = false;
    attribute :>> actuationKind = "brushless DC servo with harmonic drive";
    out port pDriveOut : PhysicalPort;
}

part instrShaft : MechanicalPart {
    in port pDriveIn : PhysicalPort;
    @MemoIdentity { :>> providedId = "SR-HW-002"; :>> label = "Instrument shaft"; }
    attribute :>> mechanicalFunction = "transmits actuation to end effector";
    attribute :>> patientContact = true;
    attribute :>> contactNature = "internal tissue, direct";
    attribute :>> contactDuration = "limited (<24 h)";
}

part elHapticGrip : OperatorInterfaceElement {
    @MemoIdentity { :>> providedId = "SR-UI-001"; :>> label = "Haptic master grip"; }
    attribute :>> patientContact = false;
    attribute :>> formKind = OperatorInterfaceFormKind::hapticIndicator;
    attribute :>> guardedAgainstInadvertentActuation = true;
}

dependency chMotionMonitor to chMotionPrimary;
