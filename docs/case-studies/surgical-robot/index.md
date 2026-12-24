# Surgical robot

The surgical robot model connects a surgeon’s console, a patient cart with instrument arms and a vision tower. Two books describe the same fictional system. **Surgical Robot Architecture** shows how the system works. **Surgical Robot Assurance** covers requirements, risks, cybersecurity and verification.

[Open the robot in Architect](https://memoarchitect.com/memo-surgical-robotics-example/models/surgical-robotic-system/architect/) · [Browse the source model](https://github.com/memoarchitect/memo-surgical-robotics-example/tree/main/surgical-robotic-system/model/catalog)

## Review unintended motion

A reviewer wants to know how the robot detects a discrepancy in joint position. Start with the function that checks position. Then inspect the risk control and the test that evaluates it.

[![The architecture allocates the position check to safetyMonitorSw. The position mismatch test checks the control that mitigates unintended motion.](../../assets/modeling/robot-review.svg){ .memo-presentation-graphic }](../../assets/modeling/robot-review.svg)

### Architecture

Open **Surgical Robot Architecture**. Follow the teleoperation function to `checkJointPositions`. Its allocation identifies the software responsible for the check.

```sysml
allocate teleoperateInstruments.checkJointPositions
    to surgicalSoftware.safetyMonitorSw;
```

### Assurance

Open **Surgical Robot Assurance**. Find the hazard `unintendedMotion` and the control `independentPositionMonitor`. The control points to the hazard it mitigates.

```sysml
connection : Mitigates
    connect independentPositionMonitor to unintendedMotion;
```

The subject of `positionMismatchTest` is the control. The test case describes the check. A conclusion about a specific robot configuration also needs the result of that check.

[Inspect the clinical and safety records](https://github.com/memoarchitect/memo-surgical-robotics-example/blob/main/surgical-robotic-system/model/catalog/clinical_safety.sysml) · [Review the smaller interlock example](../../examples/surgical-robot.md)
