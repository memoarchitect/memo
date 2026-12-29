package memo_examples_sysml_diagram_samples_samples_context_sides_view {
    private import memo::*;
    // Context sample with all four sides of the boundary: people, external
    // systems, the surroundings, and the conditions imposed from outside. Two
    // people and two systems, so each side also shows how it stacks.
    private import ScalarValues::*;


    part weatherStation : OperationalEntity {
        @MemoIdentity { :>> label = "Weather station"; }
        attribute :>> entityKind = OperationalEntityKind::device;
        attribute :>> responsibility = "Measures the local weather and reports it.";
    }

    part observer : User { @MemoIdentity { :>> label = "Observer"; } }
    part installer : User { @MemoIdentity { :>> label = "Installer"; } }
    part forecastService : OperationalEntity {
        @MemoIdentity { :>> label = "Forecast service"; }
        attribute :>> entityKind = OperationalEntityKind::externalSystem;
    }
    part timeServer : OperationalEntity {
        @MemoIdentity { :>> label = "Time server"; }
        attribute :>> entityKind = OperationalEntityKind::externalSystem;
    }
    part mountainSite : UseContext { @MemoIdentity { :>> label = "Mountain site"; } }
    part radioRules : UseContext { @MemoIdentity { :>> label = "Radio spectrum rules"; } }

    connection observerReads : InteractsInContext connect observer to weatherStation {
        attribute :>> contextSide = ContextSideKind::'actor';
        attribute :>> interactionLabel = "Reads the measurements";
    }
    connection installerSetsUp : InteractsInContext connect installer to weatherStation {
        attribute :>> contextSide = ContextSideKind::'actor';
        attribute :>> interactionLabel = "Mounts and levels it";
    }
    connection forecastReceives : InteractsInContext connect forecastService to weatherStation {
        attribute :>> contextSide = ContextSideKind::externalSystem;
        attribute :>> interactionLabel = "Asks for hourly reports";
    }
    connection timeSets : InteractsInContext connect timeServer to weatherStation {
        attribute :>> contextSide = ContextSideKind::externalSystem;
        attribute :>> interactionLabel = "Sets the clock";
    }
    connection siteExposes : InteractsInContext connect mountainSite to weatherStation {
        attribute :>> contextSide = ContextSideKind::environment;
        attribute :>> interactionLabel = "Exposes it to ice and wind";
    }
    connection rulesLimit : InteractsInContext connect radioRules to weatherStation {
        attribute :>> contextSide = ContextSideKind::'constraint';
        attribute :>> interactionLabel = "Limits transmit power";
    }
}
