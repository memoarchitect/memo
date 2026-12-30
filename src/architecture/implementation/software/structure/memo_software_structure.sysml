// Software module view (§11; IEC 62304 5.3-5.4). Following the SEI Views and
// Beyond viewtypes, modules are implementation/code units; interacting runtime
// elements are SoftwareComponents in
// memo_architecture_implementation_software_runtime, and allocation lives in
// memo_architecture_realization_deployment.
package memo_architecture_implementation_software_structure {
    private import AADL;
    private import Metaobjects::SemanticMetadata;
    private import ScalarValues::*;

    private import memo_core_elements::*;
    private import memo_core_enumerations_standards::*;
    private import memo_core_enumerations_implementation::*;
    private import memo_core_relationships::*;
    private import memo_architecture_logical_structure::*;

    // IEC 62304 §3.25: a SOFTWARE ITEM is "any identifiable part of a computer
    // program". It is the general, recursive term — a SOFTWARE SYSTEM (§3.24)
    // is the top item and a SOFTWARE UNIT (§3.26) is one not subdivided
    // further; both are software items. So this is a base, not a fourth
    // sibling of system/module/component.
    //
    // It exists because §4.3 classifies, and §5.3–5.4 decompose, SOFTWARE
    // ITEMS — not "modules" or "components" specifically. Anything the
    // standard obliges at item level therefore belongs here, and every
    // software view inherits it rather than re-declaring it: the code view
    // (SoftwareModule), the runtime view (SoftwareComponent), the system, and
    // the user interface (memo_architecture_implementation_ui::UIElement).
    // Structural software decomposition is part-native. The standard's
    // "software item" is this part, not an `item def`: exchanged or stored
    // values are DataItem, below.
    abstract part def SoftwareElement specializes MemoProductItem {
        @MemoIdentity { :>> label = "Software element"; }
        attribute safetyClass : SafetyClassKind;
        attribute complexity : ComplexityKind;
    }

    part def SoftwareSystem specializes SoftwareElement {
        @MemoIdentity { :>> label = "Software system"; }
        part subsystem : SoftwareSubsystem[0..*];
        part element : SoftwareElement[0..*];
    }

    part def SoftwareSubsystem specializes SoftwareElement {
        @MemoIdentity { :>> label = "Software subsystem"; }
        part subsystem : SoftwareSubsystem[0..*];
        part element : SoftwareElement[0..*];
    }

    // Module-view element (design responsibility). Runtime properties
    // (period, deadline, execution time, scheduling) live on AADL::Thread
    // through SoftwareThread in memo_architecture_implementation_software_runtime.
    // item / unit / package / library / code / firmware (IEC 62304). SOUP is
    // a type (SOUPSoftwareModule), not a value here.
    enum def ModuleKind {
        enum 'item';
        enum unit;
        enum 'package';
        enum 'library';
        enum code;
        enum firmware;
    }

    // A module holds no version: a `ReleaseRecord` that is `#ReleaseOf` it does.
    part def SoftwareModule specializes SoftwareElement {
        @MemoIdentity { :>> label = "Software module"; }
        attribute moduleKind : ModuleKind;
        attribute responsibility : String;
        // module-kind-specific detail (set only for the relevant moduleKind)
        attribute iec62304Role : String[0..1];
        attribute implementationLanguage : String[0..1];
        attribute namespacePath : String[0..1];
        attribute internallyDeveloped : Boolean[0..1];
        attribute updateMechanism : String[0..1];
    }

    // Callable sequential code unit (AADL Subprogram, SAE AS5506 §5.2),
    // owned by the SoftwareModule that defines it. A SoftwareThread names the
    // subprograms it calls via `ref part`, keeping module ownership separate
    // from runtime call graphs.
    part def SoftwareSubprogram specializes SoftwareElement, AADL::Subprogram {
        @MemoIdentity { :>> label = "Software subprogram"; }
    }

    part def Algorithm specializes MemoPart {
        @MemoIdentity { :>> label = "Algorithm"; }
        attribute algorithmKind : String;
        attribute inputSummary : String;
        attribute outputSummary : String;
        attribute clinicalPerformanceClaim : String;
    }
    part def DataModel specializes MemoPart {
        @MemoIdentity { :>> label = "Data model"; }
        attribute schemaReference : String;
        attribute persistenceScope : String;
    }
    part def ConfigurationArtifact specializes MemoProductItem {
        @MemoIdentity { :>> label = "Configuration artifact"; }
        attribute configurationScope : String;
        attribute version : String;
    }

    // Data content that may be stored or exchanged through ports. Named
    // DataItem, not SoftwareItem: IEC 62304 uses "software item" for a
    // structural part of a program (a SoftwareElement here), and the item
    // family is the exchanged or stored value.
    //
    // Data has parts at any depth (`item trackingData : TrackingData;`), its
    // stages are forms that specialize it, and what must hold for it is asserted
    // on it once. Data that carries other data on a wire (a message, a stored
    // record, a file) is a DataItem too; a `DataMapping` says which of its
    // fields holds which part of the data it carries.
    abstract item def DataItem specializes MemoItem {
        @MemoIdentity { :>> label = "Data item"; }
        attribute schemaIdentifier : String;
        attribute schemaVersion : String;
        attribute semantics : String;
        attribute unit : String;
        attribute encoding : String;
        attribute timestampRequired : Boolean;
    }

    // Which field of one DataItem holds which part of another: how data is
    // carried in a message, a stored record or a file, which are DataItems
    // themselves. One mapping per pair of types: every usage of the carrying
    // type that carries that data reuses it, so the meaning of a field is
    // stated once and not per port, per topic or per hop.
    //
    // A field maps to whatever level it holds: a leaf value, a part, or the
    // whole data. A carrier may hold only some of the data (the rest is visibly
    // not on that wire), and one carrier may hold fields from several parts.
    //
    //     occurrence def TrackingInPoseMsg :> DataMapping {
    //         item :>> data : TrackingData;
    //         item :>> wire : PoseStampedMsg;
    //         bind data.tipPose.position.x = wire.pose.position.x;
    //         bind data.tipPose.orientation = wire.pose.orientation;
    //         bind data.measuredNs = wire.header.stampNs;
    //     }
    abstract occurrence def DataMapping specializes MemoElement {
        @MemoIdentity { :>> label = "Data mapping"; }
        item data : DataItem;
        // `wire`, not `message`: `message` is a reserved word in SysML v2.
        item wire : DataItem;
    }

    // SOUP and OTS (IEC 62304 §3.29). The standard's SOUP definition covers
    // off-the-shelf software and also previously developed software that
    // lacks development records, so OTS is the narrower type: every OTS
    // module is SOUP, and SOUP also covers legacy in-house code with no
    // supplier, license or package to record. SOUP is a type, not a
    // module-kind value; the CR-MED-015..017 closure rules apply to it and so
    // to OTS.
    //
    // A SOUP item is a direct dependency: software the device's own software
    // uses itself. What that software brings along is in the SBOM, which lists
    // all software. The two are never one record.
    //
    // A SOUP item carries what does not change from version to version: its
    // supplier here, and the license and package location of a bought or
    // downloaded package on OTSSoftwareModule. Version, checksum and the
    // evaluated anomaly list (§8.1.2, §7.1.3) differ by version, so they sit on
    // a `SOUPVersion` that is `#ReleaseOf` the item, one per version. A
    // product release `#Contains` the versions it ships, so one master list of
    // items and versions serves every product.
    //
    // Its safety class is the `safetyClass` every software element has.
    //
    // The label is the name people read; `libraryName` is the name code imports
    // and package managers use. Neither holds the version.
    //
    // A SOUP item made of components nests them, as all software structure does:
    //
    //   part uiToolkit : OTSSoftwareModule {
    //       @MemoIdentity { :>> label = "UI toolkit"; }
    //       attribute :>> libraryName = "uitk";
    //       part widgets : OTSSoftwareModule { attribute :>> libraryName = "uitk.widgets"; }
    //   }
    //
    // Software depends on the component it uses, or on the whole item. A
    // component is supplied and versioned with the item that holds it, unless it
    // has versions of its own.
    // How software uses a SOUP item: as code in its own process, or as a program
    // beside it, which a failure of the item is then contained in.
    enum def SOUPIntegrationKind {
        enum codeImport;
        enum dynamicLink;
        enum staticLink;
        enum separateProcess;
        enum operatingSystemService;
    }

    // The documentation level an FDA submission gives for the item.
    enum def DocumentationLevelKind {
        enum basic;
        enum enhanced;
    }

    part def SOUPSoftwareModule specializes SoftwareModule {
        @MemoIdentity { :>> label = "SOUP software module"; }
        attribute libraryName : String[0..1];
        attribute supplier : String[0..1];
        attribute integrationKind : SOUPIntegrationKind[0..1];
        attribute documentationLevel : DocumentationLevelKind[0..1];
        // What a failure of the item could do, and why that is acceptable.
        attribute riskAcceptance : String[0..1];
        // Whether the supplier's anomaly list has to be evaluated for each version. `false` needs
        // `riskAcceptance` to say why (CR-MED-015); left out, it has to be.
        attribute anomalyReviewRequired : Boolean[0..1];
        attribute sourceCodeAvailable : Boolean[0..1];
        // How the item is maintained, also after its supplier stops supporting it.
        attribute supportPlan : String[0..1];
    }
    part def OTSSoftwareModule specializes SOUPSoftwareModule {
        @MemoIdentity { :>> label = "OTS software module"; }
        attribute licenseExpression : String;
        attribute packageUrl : String;
    }

    // One call our software makes to the API of a SOUP item. Its label is the
    // call as the supplier names it.
    //
    // What the SOUP item does for our software is a SOUP function: a
    // `ComponentFunction` allocated to the item, worded as our need. The
    // function `perform`s the calls that carry it out, and requirements and
    // failure modes stay on the function, so replacing a call does not touch
    // them. An API belongs to a version, so the call names each `SOUPVersion` it
    // was checked against. The item follows from the version, so a call is not
    // allocated.
    //
    //   action sortReadings : ComponentFunction { perform apiSort; }
    //   allocate sortReadings to numericsLibrary;
    //   action apiSort : APICall { @MemoIdentity { :>> label = "numerics.sort"; } }
    //   #CallsVersion dependency from apiSort to numericsLibrary_2_1;
    action def APICall specializes MemoAction {
        @MemoIdentity { :>> label = "API call"; }
    }

    enum def SbomFormatKind {
        enum spdx;
        enum cycloneDx;
        enum other;
    }

    // An SBOM lists all software in the device: its own, SOUP, and everything
    // those bring along. It is a document; its entries are inventory records. An entry
    // names one software element and says what is known about it as shipped.
    // Vulnerabilities, anomalies and risks are separate objects that point at
    // the entry; they are not attributes of the document.
    part def SBOMEntry specializes MemoProductItem {
        @MemoIdentity { :>> label = "SBOM entry"; }
        attribute componentName : String;
        attribute version : String;
        attribute supplier : String;
        attribute licenseExpression : String;
        attribute checksum : String;
        attribute packageUrl : String;
        // The Common Platform Enumeration name, which vulnerability databases
        // are searched by.
        attribute cpe : String[0..1];
        attribute bomReference : String;
        ref inventoriedElement : SoftwareElement[0..1];
    }
    part def SoftwareBillOfMaterials specializes MemoPart {
        @MemoIdentity { :>> label = "Software bill of materials"; }
        attribute sbomFormat : SbomFormatKind;
        attribute specVersion : String;
        attribute generationTool : String;
        attribute generatedOn : String;
        part sbomEntry : SBOMEntry[0..*];
    }

    // One module using another is a native `dependency`: write `dependency
    // <usingModule> to <usedModule>;`.

    // ── Relations owned by this package ─────────────────────────────
    // Moved out of memo_core_relationships: their ends are typed against
    // types declared here, and core must not depend on a domain package.
    connection def DependsOnSoup :> MemoRelationship {
        @MemoIdentity { :>> label = "Depends on SOUP"; }
        end component : MemoPart :>> source;
        end soupItem : SoftwareElement :>> target;
    }
}
