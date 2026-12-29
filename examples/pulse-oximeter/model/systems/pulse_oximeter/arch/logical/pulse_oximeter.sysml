// Pulse Oximeter end-to-end learning example:
// Hardware, Operational, Functional Flow, Requirements, Risk, and Verification
// (TestWorkflow, TestScenario, telemetry-backed TestRun, transitive Test -> Function -> Requirement).
package pulse_oximeter_model {
    private import memo::*;
    private import ScalarValues::*;

    // ── System & Hardware ───────────────────────────────────────────────
    part def PulseOximeterSystem specializes System {
        @MemoIdentity { :>> providedId = "POX-SYS-001"; :>> label = "Pulse Oximeter"; }
    }
    part pulseOximeter : PulseOximeterSystem;

    // The hardware is a tree of its own that realizes the system; it is not part of the logical tree.
    part pulseOximeterHardware : HardwareSystem {
        @MemoIdentity { :>> providedId = "POX-HW-000"; :>> label = "Pulse oximeter hardware"; }
        part mainUnit : HardwareAssembly {
            @MemoIdentity { :>> providedId = "POX-HW-001"; :>> label = "Main processing unit"; }
        }
        part fingerProbe : HardwareAssembly {
            @MemoIdentity { :>> providedId = "POX-HW-002"; :>> label = "Optical finger probe"; }
        }
    }
    allocation pulseOximeterToHardware : RealizedBy allocate pulseOximeter to pulseOximeterHardware;

    // ── Functional Flow ─────────────────────────────────────────────────
    action measureSpO2 : SystemFunction {
        @MemoIdentity { :>> providedId = "POX-FN-001"; :>> label = "Measure SpO2"; }
        doc /* Acquires optical PPG waveforms and computes arterial oxygen saturation (SpO2). */
    }
    action annunciateLowSpO2 : SystemFunction {
        @MemoIdentity { :>> providedId = "POX-FN-002"; :>> label = "Annunciate low SpO2 alarm"; }
        doc /* Triggers audible and visual alarm when SpO2 falls below the configured threshold. */
    }

    // ── Requirements & Risk ─────────────────────────────────────────────
    requirement needReliableSpO2 : Need {
        @MemoIdentity { :>> providedId = "POX-NEED-001"; :>> label = "Reliable hypoxemia detection"; }
        doc /* Clinicians need timely detection and alerting of hypoxemia at the bedside. */
    }
    requirement reqLowSpO2Alarm : Requirement {
        @MemoIdentity { :>> providedId = "POX-REQ-001"; :>> label = "Low SpO2 alarm latency"; }
        doc /* The pulse oximeter shall annunciate a low SpO2 alarm within 5 seconds of threshold crossing. */
    }
    connection : DerivesFrom connect needReliableSpO2 to reqLowSpO2Alarm;
    satisfy reqLowSpO2Alarm by annunciateLowSpO2;

    item missedHypoxemiaHazard : Hazard {
        @MemoIdentity { :>> providedId = "POX-HAZ-001"; :>> label = "Missed hypoxemia"; }
        attribute :>> severity = SeverityKind::serious;
    }
    part lowSpO2AlarmControl : RiskControlMeasure {
        @MemoIdentity { :>> providedId = "POX-RC-001"; :>> label = "Independent low SpO2 alarm monitor"; }
        attribute :>> controlKind = RiskControlKind::alarm;
    }

    // ── Verification: TestWorkflow, TestScenario & Telemetry TestRun ────
    verification vcLowSpO2AlarmLatency : VerificationCase {
        @MemoIdentity { :>> providedId = "POX-VC-001"; :>> label = "Verify low SpO2 alarm latency"; }
        attribute :>> methodKind = MemoVerificationMethodKind::test;
        attribute :>> acceptanceCriteria = "Audible and visual alarm activates within 5.0 s of simulated SpO2 drop below 90%.";
        subject verified : Base::Anything[*] = (reqLowSpO2Alarm, lowSpO2AlarmControl);
        objective { verify reqLowSpO2Alarm; }
    }

    part pulseOximeterBenchSuite : TestWorkflow {
        @MemoIdentity { :>> providedId = "POX-TWF-001"; :>> label = "Pulse oximeter bench verification suite"; }
        attribute :>> automated = true;
        attribute :>> testLevel = TestLevelKind::system;
        attribute :>> testEnvironment = TestEnvironmentKind::bench;
        attribute :>> trigger = "Release candidate build.";
        attribute :>> preCondition = "Optical simulator attached to finger probe; alarm threshold set to 90%.";
        attribute :>> expectedResult = "Nominal SpO2 tracking and low-SpO2 alarm latency meet acceptance criteria.";
        attribute :>> postCondition = "Telemetry saved to MCAP log.";

        action nominalSpO2Scenario : TestScenario {
            @MemoIdentity { :>> providedId = "POX-TSC-001"; :>> label = "Nominal SpO2 tracking scenario"; }
            attribute :>> scenarioKind = ScenarioKind::nominal;
            attribute :>> automated = true;
            perform measureSpO2;
        }
        action lowSpO2AlarmScenario : TestScenario {
            @MemoIdentity { :>> providedId = "POX-TSC-002"; :>> label = "Simulated desaturation alarm scenario"; }
            attribute :>> scenarioKind = ScenarioKind::alternate;
            attribute :>> automated = true;
            attribute :>> trigger = "Simulator drops SpO2 from 98% to 85%.";
            attribute :>> expectedResult = "Alarm annunciates within 5.0 s.";
            perform annunciateLowSpO2;
        }
    }
    connection : ExercisesFunction connect pulseOximeterBenchSuite.lowSpO2AlarmScenario to annunciateLowSpO2;

    part runLowSpO2Bench01 : TestRun {
        @MemoIdentity { :>> providedId = "POX-TR-001"; :>> label = "Bench run 01 — low SpO2 alarm"; }
        attribute :>> verdict = VerificationCases::VerdictKind::pass;
        attribute :>> softwareVersion = "1.0.0";
        attribute :>> telemetryUri = "telemetry/pox_low_spo2_run01.mcap";
        attribute :>> telemetryFormat = TelemetryFormatKind::mcap;
        attribute :>> plotLayoutRef = "layouts/pox_alarm_latency.xml";
        attribute :>> anomalySummary = "0 NaN/Inf samples; alarm latency measured at 2.1 s.";
    }
    connection : ProducesEvidence connect vcLowSpO2AlarmLatency to runLowSpO2Bench01;
}
