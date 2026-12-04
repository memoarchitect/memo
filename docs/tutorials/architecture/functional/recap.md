# Functional: complete example

The example decomposes oxygen-saturation measurement into sensing and computation, connects their parameters and records behavioral and timing requirements. A state machine describes operating modes, while a functional flow reuses the functions at named positions.

```sysml
package layer_functional {
    private import memo::*;

    part def OximeterSystem specializes System;
    part oximeter : OximeterSystem {
        @MemoIdentity { :>> label = "Pulse oximeter"; }
    }
    part sensing : LogicalComponent {
        @MemoIdentity { :>> label = "Sensing channel"; }
    }
    part processing : LogicalComponent {
        @MemoIdentity { :>> label = "Processing channel"; }
    }

    item def PhotoSignal specializes InterfaceItem {
        @MemoIdentity { :>> label = "Photodiode signal"; }
        attribute :>> itemKind = InterfaceItemKind::signal;
    }

    action fnMeasureSpO2 : SystemFunction {
        @MemoIdentity { :>> providedId = "FN-1"; :>> label = "Measure oxygen saturation"; }
        attribute :>> functionCategory = "monitoring";

        action fnSenseLight : ComponentFunction {
            @MemoIdentity { :>> providedId = "FN-2"; :>> label = "Sense transmitted light"; }
            attribute :>> actionKind = ActionKind::sense;
            out item photoSignal : PhotoSignal;
        }
        action fnComputeSpO2 : ComponentFunction {
            @MemoIdentity { :>> providedId = "FN-3"; :>> label = "Compute SpO2"; }
            attribute :>> actionKind = ActionKind::compute;
            in item photoSignal : PhotoSignal;
        }
        first fnSenseLight then fnComputeSpO2;

        flow fxSignal : FunctionalTransfer from fnSenseLight.photoSignal to fnComputeSpO2.photoSignal {
            @MemoIdentity { :>> label = "Photodiode signal to computation"; }
            attribute :>> flowKind = FlowKind::measurement;
            attribute :>> latencyBudgetMs = 200 [milli*s];
        }
    }
    allocate fnMeasureSpO2 to oximeter;
    allocate fnMeasureSpO2.fnSenseLight to sensing;
    allocate fnMeasureSpO2.fnComputeSpO2 to processing;

    requirement bpNoValueOnPoorSignal : BehaviorProperty {
        @MemoIdentity { :>> providedId = "BP-1"; :>> label = "No value shown on a poor signal"; }
        attribute :>> propertyKind = BehaviorPropertyKind::safetyProperty;
        attribute :>> languageKind = PropertyLanguageKind::naturalLanguage;
        attribute :>> formalExpression = "whenever the signal quality is below threshold, no SpO2 value is displayed";
    }
    satisfy bpNoValueOnPoorSignal by fnMeasureSpO2;

    requirement tcReadingLatency : TimingConstraint {
        @MemoIdentity { :>> providedId = "TC-1"; :>> label = "Reading within one second"; }
        attribute :>> constraintKind = TimingConstraintKind::latency;
        attribute :>> maxMs = 1 [s];
        ref :>> referenceElement = fnMeasureSpO2;
        attribute :>> verificationMethod = MemoVerificationMethodKind::test;
    }

    state oximeterModes : StateMachine {
        @MemoIdentity { :>> label = "Oximeter modes"; }
        state standby : MemoState {
            attribute :>> stateKind = StateKind::mode;
        }
        state measuring : MemoState {
            attribute :>> stateKind = StateKind::mode;
        }
        transition tStart first standby then measuring {
            @TransitionRecord { :>> trigger = "finger detected"; }
        }
        transition tStop first measuring then standby {
            @TransitionRecord { :>> trigger = "finger removed"; }
        }
    }

    action fcSpotReading : FunctionalFlow {
        @MemoIdentity { :>> providedId = "FF-1"; :>> label = "Produce a spot reading"; }
        attribute :>> flowCategory = FunctionalFlowKind::nominal;
        action sense :> fnMeasureSpO2.fnSenseLight;
        action compute :> fnMeasureSpO2.fnComputeSpO2;
        first sense then compute;
        flow senseToCompute : FunctionalTransfer from sense.photoSignal to compute.photoSignal {
            attribute :>> flowKind = FlowKind::measurement;
        }
    }
}
```

[Return to the layer](../../../ontology/functional.md).
