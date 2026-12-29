package memo_examples_sysml_diagram_samples_samples_state_labels_view {
    private import memo::*;
    // State label sample. Transitions that carry a trigger, a guard and an
    // effect, one that returns to its own state, one that crosses into a nested
    // state, and one with only a name.
    private import ScalarValues::*;


    state doorModes : StateMachine {
        @MemoIdentity { :>> label = "Door modes"; }

        state doorClosed : MemoState { attribute :>> stateKind = StateKind::mode; @MemoIdentity { :>> label = "Closed"; } }
        state doorMoving : MemoState {
            attribute :>> stateKind = StateKind::mode;
            @MemoIdentity { :>> label = "Moving"; }
            state doorOpening : MemoState {
                attribute :>> stateKind = StateKind::mode;
                @MemoIdentity { :>> label = "Opening"; }
                // A composite inside a composite.
                state openingFast : MemoState { attribute :>> stateKind = StateKind::logical; @MemoIdentity { :>> label = "Fast"; } }
                state openingSlow : MemoState { attribute :>> stateKind = StateKind::logical; @MemoIdentity { :>> label = "Slow"; } }
                transition tBrake first openingFast then openingSlow {
                    @MemoIdentity { :>> label = "brake"; } @TransitionRecord { :>> trigger = "nearEndStop"; }
                }
            }
            state doorClosing : MemoState { attribute :>> stateKind = StateKind::mode; @MemoIdentity { :>> label = "Closing"; } }
            transition tReverse first doorClosing then doorOpening {
                @MemoIdentity { :>> label = "reverse"; } @TransitionRecord { :>> trigger = "obstacleSeen"; :>> effectSummary = "Sound the chime"; }
            }
        }
        state doorOpen : MemoState { attribute :>> stateKind = StateKind::mode; @MemoIdentity { :>> label = "Open"; } }

        transition tOpen first doorClosed then doorMoving {
            @MemoIdentity { :>> label = "open"; }
            @TransitionRecord { :>> trigger = "buttonPressed"; :>> guardSummary = "not locked"; :>> effectSummary = "Start the motor"; }
        }
        transition tOpened first doorMoving then doorOpen {
            @MemoIdentity { :>> label = "opened"; } @TransitionRecord { :>> trigger = "endStopReached"; }
        }
        // Back to the same state: the hold time starts again.
        transition tHold first doorOpen then doorOpen {
            @MemoIdentity { :>> label = "hold"; } @TransitionRecord { :>> trigger = "personInDoorway"; }
        }
        // A label longer than the line has room for.
        transition tClose first doorOpen then doorMoving {
            @MemoIdentity { :>> label = "close"; }
            @TransitionRecord { :>> trigger = "holdTimeElapsed"; :>> guardSummary = "doorway clear and no emergency release is active"; }
        }
        // No trigger, guard or effect, so the line shows its name. The name is optional.
        transition tClosed first doorMoving then doorClosed;
    }
}
