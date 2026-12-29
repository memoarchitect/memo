// Focused example: a small model to query from Python. An illustrative patient
// warmer with typed hardware ports, software that satisfies requirements, and
// a risk trace. Two gaps are left in on purpose for the queries to find: a
// hazard with no risk control, and a requirement that nothing satisfies.
package memo_examples_patient_warmer {
    private import memo::*;
    private import ScalarValues::*;

    part def PatientWarmerSystem specializes memo_architecture_logical_structure::System {
        attribute :>> systemBoundaryDescription = "The patient warmer: controller, temperature sensors and heater. The patient and the mains supply are outside it.";
    }
    part patientWarmer : PatientWarmerSystem;

    // Hardware. Two sensor boards of one type, so each has its own ports.
    part def TemperatureSensorBoard specializes HardwareAssembly {
        port bus : SpiPeripheralPort;
        port probe : VoltageSignalPort;
    }
    part warmerHardware : HardwareSystem {
        @MemoIdentity { :>> providedId = "PW-HW-001"; :>> label = "Patient warmer hardware"; }
        part controller : ElectronicComponent {
            @MemoIdentity { :>> providedId = "PW-HW-002"; :>> label = "Controller board"; }
            port service : Usb2Port;
            port skinBus : SpiControllerPort;
            port airBus : SpiControllerPort;
            port heaterDrive : PulsePort;
            port supply : DcSupplyPort;
        }
        part skinSensor : TemperatureSensorBoard {
            @MemoIdentity { :>> providedId = "PW-HW-003"; :>> label = "Skin temperature sensor"; }
        }
        part airSensor : TemperatureSensorBoard {
            @MemoIdentity { :>> providedId = "PW-HW-004"; :>> label = "Air temperature sensor"; }
        }
        part heater : ElectronicComponent {
            @MemoIdentity { :>> providedId = "PW-HW-005"; :>> label = "Heater"; }
            port drive : PulsePort;
            port mains : MainsPowerPort;
        }
        interface skinLink : PhysicalInterface connect controller.skinBus to skinSensor.bus {
            attribute :>> signalingKind = SignalingKind::digital;
        }
        interface airLink : PhysicalInterface connect controller.airBus to airSensor.bus {
            attribute :>> signalingKind = SignalingKind::digital;
        }
        interface heaterLink : PhysicalInterface connect controller.heaterDrive to heater.drive {
            attribute :>> signalingKind = SignalingKind::pulse;
        }
    }

    // Software.
    part temperatureControl : SoftwareModule {
        attribute :>> moduleKind = ModuleKind::'item';
        @MemoIdentity { :>> providedId = "PW-SW-001"; :>> label = "Temperature control"; }
        attribute :>> safetyClass = SafetyClassKind::C;
    }
    part overTemperatureCutoff : SoftwareModule {
        attribute :>> moduleKind = ModuleKind::'item';
        @MemoIdentity { :>> providedId = "PW-SW-002"; :>> label = "Over-temperature cutoff"; }
        attribute :>> safetyClass = SafetyClassKind::C;
    }

    // Requirements. Nothing satisfies the third one yet.
    requirement reqHoldTemperature : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "PW-REQ-001"; :>> label = "Hold the set temperature"; }
        doc /* The warmer shall hold the skin temperature within 0.5 degrees Celsius of the set value. */
        attribute :>> status = ElementStatusKind::draft;
    }
    requirement reqCutOff : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "PW-REQ-002"; :>> label = "Cut off the heater"; }
        doc /* The warmer shall switch the heater off when the skin temperature exceeds 38 degrees Celsius. */
        attribute :>> status = ElementStatusKind::draft;
    }
    requirement reqSensorFault : Requirement {
        attribute :>> requirementType = RequirementTypeKind::system;
        @MemoIdentity { :>> providedId = "PW-REQ-003"; :>> label = "Report a sensor fault"; }
        doc /* The warmer shall report a disconnected temperature sensor within 5 seconds. */
        attribute :>> status = ElementStatusKind::draft;
    }
    satisfy reqHoldTemperature by temperatureControl;
    satisfy reqCutOff by overTemperatureCutoff;

    // Risk. The second hazard has no control yet.
    item hazOverheating : Hazard {
        @MemoIdentity { :>> providedId = "PW-HAZ-001"; :>> label = "Patient overheated"; }
        attribute :>> hazardType = HazardTypeKind::energyExposure;
        attribute :>> severity = SeverityKind::critical;
    }
    item hazUnderheating : Hazard {
        @MemoIdentity { :>> providedId = "PW-HAZ-002"; :>> label = "Patient not warmed"; }
        attribute :>> hazardType = HazardTypeKind::energyExposure;
        attribute :>> severity = SeverityKind::serious;
    }
    part rcmCutOff : RiskControlMeasure {
        @MemoIdentity { :>> providedId = "PW-RCM-001"; :>> label = "Independent heater cutoff"; }
        attribute :>> controlKind = RiskControlKind::protectiveMeasure;
    }
    connection : Mitigates connect rcmCutOff to hazOverheating;
    connection : ControlImplementedBy connect rcmCutOff to overTemperatureCutoff;
    connection : DerivesFrom connect hazUnderheating to reqHoldTemperature;
    connection : DerivesFrom connect hazOverheating to reqCutOff;
    connection : DerivesFrom connect hazUnderheating to reqSensorFault;

    // Illustrative: authored for this example, not the record of a real test.
    verification vcTemperature : VerificationCase {
        @MemoIdentity { :>> providedId = "PW-VC-001"; :>> label = "Verify temperature control and cutoff"; }
        attribute :>> methodKind = MemoVerificationMethodKind::test;
        attribute :>> acceptanceCriteria = "The set temperature is held, and the heater is off above 38 degrees Celsius";
        subject verified : Base::Anything[*] = (temperatureControl, overTemperatureCutoff, rcmCutOff);
    }
}
