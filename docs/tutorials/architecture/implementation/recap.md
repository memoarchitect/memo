# Implementation: complete example

Compile this example alongside the [logical example](../logical/recap.md); its imports refer to those existing packages.


The example realizes the logical channels with software and probe hardware. It separates code modules, runtime tasks and the rendered UI, then records the supplied kernel and its SBOM entry.

```sysml
package layer_implementation {
    private import memo::*;
    private import layer_logical::*;
    private import ModelingMetadata::*;

    part clinician : User {
        @MemoIdentity { :>> label = "Ward clinician"; }
    }
    requirement needReading : Need {
        @MemoIdentity { :>> label = "Oxygen reading"; }
        attribute :>> needKind = NeedKind::clinicalUser;
        doc /* A clinician needs to see the patient's oxygen saturation. */
    }
    requirement reqSpo2Reading : Requirement {
        @MemoIdentity { :>> label = "SpO2 reading"; }
        attribute :>> requirementType = RequirementTypeKind::system;
        doc /* The oximeter shall show an SpO2 reading, updated once per second. */
    }
    connection : HeldBy connect needReading to clinician;
    connection : DerivesFrom connect needReading to reqSpo2Reading;
    satisfy reqSpo2Reading by oximeter;

    requirement reqComputeSpo2 : Requirement {
        @MemoIdentity { :>> label = "Compute SpO2"; }
        attribute :>> requirementType = RequirementTypeKind::software;
        doc /* The firmware shall compute SpO2 from the red and infrared signal
             * once per second. */
    }
    requirement reqShowReading : Requirement {
        @MemoIdentity { :>> label = "Show the reading"; }
        attribute :>> requirementType = RequirementTypeKind::software;
        doc /* The display shall show the latest SpO2 reading in percent. */
    }
    requirement reqRtosScheduling : Requirement {
        @MemoIdentity { :>> label = "Kernel scheduling"; }
        attribute :>> requirementType = RequirementTypeKind::software;
        doc /* The kernel shall run the measurement task every 20 ms with
             * fixed-priority preemption. */
    }

    part firmware : SoftwareSystem {
        @MemoIdentity { :>> label = "Oximeter firmware"; }
        attribute :>> safetyClass = SafetyClassKind::B;

        part spo2Item : SoftwareModule {
            @MemoIdentity { :>> label = "SpO2 computation"; }
            attribute :>> moduleKind = ModuleKind::'item';
            attribute :>> safetyClass = SafetyClassKind::B;
            attribute :>> responsibility = "Compute SpO2 from the photodiode signal";

            part ratioUnit : SoftwareModule {
                @MemoIdentity { :>> label = "Ratio-of-ratios"; }
                attribute :>> moduleKind = ModuleKind::unit;
                attribute :>> safetyClass = SafetyClassKind::B;
                attribute :>> responsibility = "Turn the red and infrared amplitudes into a saturation value";
                attribute :>> implementationLanguage = "C";
            }
        }

        part measurementTask : SoftwareThread {
            @MemoIdentity { :>> label = "Measurement task"; }
            attribute :>> safetyClass = SafetyClassKind::B;
            attribute :>> Dispatch_Protocol = AADL_Project::Supported_Dispatch_Protocols::Periodic as Thread_Properties::Dispatch_Protocol;
            attribute :>> Period = 20 [milli*s];
            attribute :>> Deadline = 20 [milli*s];
            attribute :>> Execution_Time = 4 [milli*s];
        }

        part rtosKernel : OTSSoftwareModule {
            @MemoIdentity { :>> label = "Real-time kernel"; }
            attribute :>> moduleKind = ModuleKind::'library';
            attribute :>> safetyClass = SafetyClassKind::B;
            attribute :>> supplier = "Kernel supplier";
            attribute :>> soupClassification = SOUPClassificationKind::classB;
            attribute :>> licenseExpression = "MIT";
            attribute :>> packageUrl = "pkg:generic/rtos-kernel";
        }
    }
    allocation : RealizedBy allocate oximeter.measurement.processing to firmware.spo2Item;
    #refinement dependency firmware::measurementTask to firmware::spo2Item;
    connection : DerivesFrom connect reqSpo2Reading to reqComputeSpo2;
    satisfy reqComputeSpo2 by firmware.spo2Item;
    satisfy reqComputeSpo2 by firmware.spo2Item.ratioUnit;
    part rtosKernel_10_6_2 : SOUPVersion {
        @MemoIdentity { :>> label = "Real-time kernel 10.6.2"; }
        attribute :>> revision = "10.6.2";
        attribute :>> checksum = "sha256:3f2a9c";
        attribute :>> knownAnomalies = "The supplier's published anomaly list was reviewed; none affects the scheduling this firmware uses";
    }
    #ReleaseOf dependency from rtosKernel_10_6_2 to firmware::rtosKernel;
    connection : DependsOnSoup connect firmware.spo2Item to firmware.rtosKernel;
    connection : DerivesFrom connect reqSpo2Reading to reqRtosScheduling;
    satisfy reqRtosScheduling by firmware.rtosKernel;

    part sbom : SoftwareBillOfMaterials {
        @MemoIdentity { :>> label = "Firmware SBOM"; }
        attribute :>> sbomFormat = SbomFormatKind::spdx;
        attribute :>> specVersion = "2.3";

        part rtosEntry : SBOMEntry {
            attribute :>> componentName = "rtos-kernel";
            attribute :>> version = "10.6.2";
            attribute :>> supplier = "Kernel supplier";
            attribute :>> packageUrl = "pkg:generic/rtos-kernel@10.6.2";
            ref :>> inventoriedElement = firmware.rtosKernel;
        }
    }

    part probe : HardwareAssembly {
        @MemoIdentity { :>> label = "Finger probe"; }
        attribute :>> responsibility = "Shine light through the finger and measure what comes out";
        attribute :>> ipRating = "IP22";

        part emitter : OpticalComponent {
            @MemoIdentity { :>> label = "LED pair"; }
            attribute :>> opticalFunction = "Emit red and infrared light";
            attribute :>> wavelengthRange = "660 nm and 940 nm";
            attribute :>> patientContact = false;
        }
        part photodiode : Sensor {
            @MemoIdentity { :>> label = "Photodiode"; }
            attribute :>> measurand = "Light transmitted through the finger";
            attribute :>> rangeSummary = "600 nm to 1000 nm";
            attribute :>> patientContact = false;
        }
        part fingerPad : HardwareComponent {
            @MemoIdentity { :>> label = "Finger pad"; }
            attribute :>> materialSummary = "Medical-grade silicone";
            attribute :>> patientContact = true;
            attribute :>> contactNature = "Intact skin";
            attribute :>> contactDuration = "Limited, under 24 hours";
        }
    }
    allocation : RealizedBy allocate oximeter.measurement.sensing to probe;

    part frontPanel : UserInterface {
        @MemoIdentity { :>> label = "Front panel"; }
        attribute :>> modality = "Visual, touch";
        attribute :>> uiTechnology = "Colour touchscreen";

        part readingScreen : UIElement {
            @MemoIdentity { :>> label = "Reading screen"; }
            attribute :>> formKind = UIElementFormKind::screen;

            part spo2Readout : UIElement {
                @MemoIdentity { :>> label = "SpO2 readout"; }
                attribute :>> formKind = UIElementFormKind::textMessage;
                attribute :>> unitsDisplayed = "%";
                attribute :>> updateRate = "Once per second";
            }
            part spotCheckButton : UIElement {
                @MemoIdentity { :>> label = "Spot-check button"; }
                attribute :>> formKind = UIElementFormKind::button;
                attribute :>> labelText = "Spot check";
            }
        }
    }
    allocation : RealizedBy allocate oximeter.display to frontPanel;
    connection : DerivesFrom connect reqSpo2Reading to reqShowReading;
    satisfy reqShowReading by frontPanel.readingScreen;
    satisfy reqShowReading by frontPanel.readingScreen.spo2Readout;

    action fnMeasureSpO2 : SystemFunction {
        @MemoIdentity { :>> label = "Measure oxygen saturation"; }
    }
    action startSpotCheck : UIAction {
        @MemoIdentity { :>> label = "Start a spot check"; }
        attribute :>> intent = InteractionIntentKind::userInput;
        attribute :>> feedbackProvided = "The readout shows a spinner until the reading settles";
        perform fnMeasureSpO2;
    }
    connection : ElementTriggersAction connect frontPanel.readingScreen.spotCheckButton to startSpotCheck;
    allocate fnMeasureSpO2 to firmware.measurementTask;
}
```

[Return to the layer](../../../ontology/implementation.md).
