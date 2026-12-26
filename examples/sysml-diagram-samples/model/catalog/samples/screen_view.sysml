package memo_examples_sysml_diagram_samples_samples_screen_view {
    private import memo::*;
    // Screen sample: a captured screen with its regions drawn over it. The
    // bounds of a region are fractions of the region it is inside.
    private import ScalarValues::*;


    part timerScreen : UIElement {
        @MemoIdentity { :>> label = "Timer screen"; }
        attribute :>> formKind = UIElementFormKind::screen;
        attribute :>> disclosureKind = UIDisclosureKind::inline;
        attribute :>> bounds { attribute :>> x = 0.0; attribute :>> y = 0.0; attribute :>> width = 1.0; attribute :>> height = 1.0; }
        attribute :>> boundaryColor = "#1B3A4B";
        attribute :>> detectionMethod = BoundsDetectionKind::manual;

        part timerDisplay : UIElement {
            @MemoIdentity { :>> label = "Time left"; }
            attribute :>> formKind = UIElementFormKind::panel;
            attribute :>> disclosureKind = UIDisclosureKind::inline;
            attribute :>> bounds { attribute :>> x = 0.1; attribute :>> y = 0.15; attribute :>> width = 0.8; attribute :>> height = 0.4; }
            attribute :>> boundaryColor = "#1565C0";
            attribute :>> detectionMethod = BoundsDetectionKind::manual;
        }
        part startButton : UIElement {
            @MemoIdentity { :>> label = "Start"; }
            attribute :>> formKind = UIElementFormKind::button;
            attribute :>> disclosureKind = UIDisclosureKind::inline;
            attribute :>> bounds { attribute :>> x = 0.1; attribute :>> y = 0.7; attribute :>> width = 0.35; attribute :>> height = 0.18; }
            attribute :>> boundaryColor = "#0F766E";
            attribute :>> detectionMethod = BoundsDetectionKind::manual;
        }
        part settingsButton : UIElement {
            @MemoIdentity { :>> label = "Settings"; }
            attribute :>> formKind = UIElementFormKind::button;
            attribute :>> disclosureKind = UIDisclosureKind::inline;
            attribute :>> bounds { attribute :>> x = 0.55; attribute :>> y = 0.7; attribute :>> width = 0.35; attribute :>> height = 0.18; }
            attribute :>> boundaryColor = "#C2410C";
            attribute :>> detectionMethod = BoundsDetectionKind::manual;
        }
    }
    part timerSettingsScreen : UIElement {
        @MemoIdentity { :>> label = "Timer settings"; }
        attribute :>> formKind = UIElementFormKind::screen;
        attribute :>> bounds { attribute :>> x = 0.0; attribute :>> y = 0.0; attribute :>> width = 1.0; attribute :>> height = 1.0; }
    }
    connection openSettings : NavigatesTo connect timerScreen.settingsButton to timerSettingsScreen;

    part timerCapture : ScreenCapture {
        @MemoIdentity { :>> label = "Timer screen capture"; }
        attribute :>> imageUri = "model/catalog/artifacts/assets/screen-captures/timerScreenLayout/timer-screen.png";
        attribute :>> imageHash = "sha256:200738b979dc24744d5a0718f711776c5640728157fa891dc7111091650c4a77";
        attribute :>> pixelWidth = 800;
        attribute :>> pixelHeight = 480;
        attribute :>> captureContext = "Drawn for this sample.";
    }
    connection : CapturesScreen connect timerCapture to timerScreen;
}
